# This sed script requires GNU sed; other implementations may produce errors.
# Run with extended regexp (-E).

# Remove comments and normalise whitespaces.
s/--.*$//
s/\t/   /g
s/[[:blank:]]+$//

# Replace several contiguous empty lines by a single one.
:a;N;$!ba;s/\n{3,}/\n/g

# Remove leading and trailing empty lines in the whole file.
s/^\n+//
s/\n+$//

# Normalise spacing around parentheses and commas.
s/[[:blank:]]+\(/ (/g
s/\([[:blank:]]*/(/g
s/[[:blank:]]+\)/)/g
s/,[[:blank:]]*/, /g

# Convert keywords to Mixed_Case.
s/\b([[:alpha:]])([[:alnum:]_]*)/\u\1\L\2/g
s/_([[:alpha:]])/_\u\1/g

# Ada reserved words are lowercase by convention.
s/\b(ABORT|ABS|ABSTRACT|ACCEPT|ACCESS|ALIASED|ALL|AND|ARRAY|AT|BEGIN|BODY|CASE|CONSTANT|DECLARE|DELAY|DELTA|DIGITS|DO|ELSE|ELSIF|END|ENTRY|EXCEPTION|EXIT|FOR|FUNCTION|GENERIC|GOTO|IF|IN|INTERFACE|IS|LIMITED|LOOP|MOD|NEW|NOT|NULL|OF|OR|OTHERS|OUT|OVERRIDING|PACKAGE|PARALLEL|PRAGMA|PRIVATE|PROCEDURE|PROTECTED|RAISE|RANGE|RECORD|REM|RENAMES|REQUEUE|RETURN|REVERSE|SELECT|SEPARATE|SOME|SUBTYPE|SYNCHRONIZED|TAGGED|TASK|TERMINATE|THEN|TYPE|UNTIL|USE|WHEN|WHILE|WITH|XOR)\b/\L&/gI
