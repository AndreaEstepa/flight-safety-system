# GNU sed program for simple, line-oriented Ada 95 indentation.
# Invoke with: sed -E -f indent_ada95.sed source.adb
#
# The hold space stores the current indentation as groups of three spaces.

s/^[[:space:]]*//

# Keep blank lines blank.
/^[[:space:]]*$/ {
    p
    d
}

# Dedent closing constructs and branch labels before printing them.
/^end([[:space:]]|;)/ {
    x
    s/   $//
    x
}
/^(else|elsif|exception)([[:space:]]|$)/ {
    x
    s/   $//
    x
}
/^begin([[:space:]]|$)/ {
    x
    s/   $//
    x
}

# Prefix this line with the indentation held from preceding open constructs.
G
s/^(.*)\n(.*)$/\2\1/
p

# A closing line has already reduced the held indentation.
/^end([[:space:]]|;)/d

# Increase indentation for a following declarative or statement region.
/^[[:space:]]*(package|task|protected|procedure|function|entry)[[:space:]].*[[:space:]]is([[:space:]]*(--.*)?)?$/ {
    x
    s/$/   /
    x
}
/^[[:space:]]*declare([[:space:]]|$)/ {
    x
    s/$/   /
    x
}
/^[[:space:]]*if[[:space:]].*[[:space:]]then([[:space:]]*(--.*)?)?$/ {
    x
    s/$/   /
    x
}
/^[[:space:]]*case[[:space:]].*[[:space:]]is([[:space:]]*(--.*)?)?$/ {
    x
    s/$/   /
    x
}
/^[[:space:]]*(for|while)[[:space:]].*[[:space:]]loop([[:space:]]*(--.*)?)?$/ {
    x
    s/$/   /
    x
}
/^[[:space:]]*loop([[:space:]]|$)/ {
    x
    s/$/   /
    x
}
/^[[:space:]]*.*[[:space:]]record([[:space:]]|$)/ {
    x
    s/$/   /
    x
}
/^[[:space:]]*select([[:space:]]|$)/ {
    x
    s/$/   /
    x
}
/^[[:space:]]*accept[[:space:]].*[[:space:]]do([[:space:]]*(--.*)?)?$/ {
    x
    s/$/   /
    x
}

# Branch lines (else/elsif) resume the current block's indentation afterwards.
/^[[:space:]]*(else|elsif)([[:space:]]|$)/ {
    x
    s/$/   /
    x
}

# BEGIN is aligned with the enclosing construct, but its statements are nested.
/^[[:space:]]*begin([[:space:]]|$)/ {
    x
    s/$/   /
    x
}

d
