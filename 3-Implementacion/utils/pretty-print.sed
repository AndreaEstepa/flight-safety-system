# Remove comments.
s/--.*$//

# Expand tabs to three spaces and remove trailing whitespace.
s/\t/   /g
s/[[:blank:]]+$//

# Normalise spacing around parentheses and commas.
s/[[:blank:]]+\(/ (/g
s/\([[:blank:]]*/(/g
s/[[:blank:]]+\)/)/g
s/,[[:blank:]]*/, /g

# Convert words to Mixed_Case.
s/\b([[:alpha:]])([[:alnum:]_]*)/\u\1\L\2/g
:capitalize_after_underscore
s/_([[:alpha:]])/_\u\1/g
t capitalize_after_underscore

# Ada reserved words are lowercase by convention.
s/\b(ABORT|ABS|ABSTRACT|ACCEPT|ACCESS|ALIASED|ALL|AND|ARRAY|AT|BEGIN|BODY|CASE|CONSTANT|DECLARE|DELAY|DELTA|DIGITS|DO|ELSE|ELSIF|END|ENTRY|EXCEPTION|EXIT|FOR|FUNCTION|GENERIC|GOTO|IF|IN|INTERFACE|IS|LIMITED|LOOP|MOD|NEW|NOT|NULL|OF|OR|OTHERS|OUT|OVERRIDING|PACKAGE|PARALLEL|PRAGMA|PRIVATE|PROCEDURE|PROTECTED|RAISE|RANGE|RECORD|REM|RENAMES|REQUEUE|RETURN|REVERSE|SELECT|SEPARATE|SOME|SUBTYPE|SYNCHRONIZED|TAGGED|TASK|TERMINATE|THEN|TYPE|UNTIL|USE|WHEN|WHILE|WITH|XOR)\b/\L&/gI
