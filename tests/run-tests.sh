#!/bin/bash
#
# odep regression tests.
#
# Usage:
#   make check          (from the build tree)
#   tests/run-tests.sh  (directly)
#
# The odep binary is expected at ../src/odep relative to this script's
# working directory; override with ODEP=/path/to/odep.

set -u

ODEP=${ODEP:-../src/odep}

if [ ! -x "$ODEP" ]; then
   echo "FAIL: odep binary not found: $ODEP (build it first: make)"
   exit 1
fi

pass=0
fail=0

ok()
{
   echo "PASS: $1"
   pass=$((pass + 1))
}

nok()
{
   echo "FAIL: $1"
   fail=$((fail + 1))
}

# ok_if <description> <command...>
ok_if()
{
   local desc="$1"; shift
   if "$@" >/dev/null 2>&1; then
      ok "$desc"
   else
      nok "$desc"
   fi
}

# not_ok_if <description> <command...>  (passes when the command fails)
not_ok_if()
{
   local desc="$1"; shift
   if "$@" >/dev/null 2>&1; then
      nok "$desc"
   else
      ok "$desc"
   fi
}

# has_edge <description> <file> <from> <to>
has_edge()
{
   local desc="$1" file="$2" from="$3" to="$4"
   if grep -q "\"$from\" -> \"$to\"" "$file" 2>/dev/null; then
      ok "$desc"
   else
      nok "$desc (expected edge \"$from\" -> \"$to\" in $file)"
   fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# ---------------------------------------------------------------- fixtures

cat > "$tmp/a.c" <<'EOF'
extern int b_func(void);
int a_func(void)
{
   return b_func();
}
EOF

cat > "$tmp/b.c" <<'EOF'
int b_func(void)
{
   return 42;
}
EOF

cat > "$tmp/d.c" <<'EOF'
int c_func(int x)
{
   return x + 1;
}
EOF

# A C++ translation unit: exercises symbol matching across C/C++ and
# references c_func() defined in d.c. extern "C" keeps the symbol
# unmangled so it matches the C definition.
cat > "$tmp/cx.cpp" <<'EOF'
extern "C" int c_func(int);

namespace ns
{
   int value()
   {
      return c_func(1);
   }
}

int main()
{
   return ns::value();
}
EOF

# References a symbol that is defined nowhere: exercises the -u option.
cat > "$tmp/e.c" <<'EOF'
extern int missing_extern(void);
int e_func(void)
{
   return missing_extern();
}
EOF

mkdir -p "$tmp/sub"
cat > "$tmp/sub/g.c" <<'EOF'
extern int h_func(void);
int g_func(void)
{
   return h_func();
}
EOF
cat > "$tmp/sub/h.c" <<'EOF'
int h_func(void)
{
   return 7;
}
EOF

CC=${CC:-gcc}
CXX=${CXX:-g++}
"$CC" -c "$tmp/a.c" -o "$tmp/a.o" || exit 1
"$CC" -c "$tmp/b.c" -o "$tmp/b.o" || exit 1
"$CC" -c "$tmp/d.c" -o "$tmp/d.o" || exit 1
"$CC" -c "$tmp/e.c" -o "$tmp/e.o" || exit 1
"$CC" -c "$tmp/sub/g.c" -o "$tmp/sub/g.o" || exit 1
"$CC" -c "$tmp/sub/h.c" -o "$tmp/sub/h.o" || exit 1
"$CXX" -c "$tmp/cx.cpp" -o "$tmp/cx.o" || exit 1
ar rcs "$tmp/libtest.a" "$tmp/a.o" "$tmp/b.o" "$tmp/d.o" || exit 1

# ---------------------------------------------------------------- tests

# 1. -h prints the menu and exits 0
if "$ODEP" -h 2>&1 | grep -q "usage:"; then
   ok "-h prints usage"
else
   nok "-h prints usage"
fi

# 2. no arguments exits non-zero
not_ok_if "no arguments exits non-zero" "$ODEP"

# 3. object dependencies are graphed
if "$ODEP" -o "$tmp/graph.dot" "$tmp" >/dev/null 2>&1; then
   has_edge "a.o depends on b.o" "$tmp/graph.dot" "a.o" "b.o"
   has_edge "cx.o depends on d.o" "$tmp/graph.dot" "cx.o" "d.o"
   if grep -q "subgraph" "$tmp/graph.dot"; then
      nok "no library clusters without -a"
   else
      ok "no library clusters without -a"
   fi
else
   nok "odep runs on a directory of object files"
fi

# 4. -j keeps object parsing on (regression: it used to toggle it off)
if "$ODEP" -j -o "$tmp/graphj.dot" "$tmp" >/dev/null 2>&1; then
   has_edge "-j still graphs a.o -> b.o" "$tmp/graphj.dot" "a.o" "b.o"
else
   nok "-j still graphs a.o -> b.o"
fi

# 5. -u graphs edges to the undefined-symbols node
if "$ODEP" -u -o "$tmp/graphu.dot" "$tmp" >/dev/null 2>&1; then
   has_edge "-u graphs e.o -> ___undef___" "$tmp/graphu.dot" "e.o" "___undef___"
else
   nok "-u graphs e.o -> ___undef___"
fi

# 6. -a parses archive members and clusters them
if "$ODEP" -a -o "$tmp/grapha.dot" "$tmp/libtest.a" >/dev/null 2>&1; then
   has_edge "archive members are graphed (a.o -> b.o)" "$tmp/grapha.dot" "a.o" "b.o"
   if grep -q 'label="libtest.a"' "$tmp/grapha.dot"; then
      ok "archive gets a cluster subgraph"
   else
      nok "archive gets a cluster subgraph"
   fi
else
   nok "odep runs on an archive"
fi

# 7. -r recurses into subdirectories
if "$ODEP" -r -o "$tmp/graphr.dot" "$tmp" >/dev/null 2>&1; then
   has_edge "-r graphs sub/g.o -> sub/h.o" "$tmp/graphr.dot" "g.o" "h.o"
else
   nok "-r graphs sub/g.o -> sub/h.o"
fi

# 8. an unwritable output path is reported, not silently ignored
not_ok_if "unwritable -o path exits non-zero" "$ODEP" -o "$tmp/nodir/graph.dot" "$tmp"

# 9. graphviz can parse the output (skipped when graphviz is absent)
if command -v dot >/dev/null 2>&1; then
   if "$ODEP" -o "$tmp/graphv.dot" "$tmp" >/dev/null 2>&1 &&
      dot -Tsvg "$tmp/graphv.dot" -o "$tmp/graphv.svg" >/dev/null 2>&1; then
      ok "graphviz parses the dot output"
   else
      nok "graphviz parses the dot output"
   fi
else
   echo "SKIP: graphviz not installed"
fi

echo
echo "tests: $((pass + fail)), passed: $pass, failed: $fail"

[ "$fail" -eq 0 ]
