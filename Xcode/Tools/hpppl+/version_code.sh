#!/bin/bash

DIR=$(dirname "$0")
cd "$DIR"

PROJECT_NAME=$(basename $(PWD))

clear
ANSI_ART=$(cat <<EOF
\e[0;m          \e[48;5;160m            \e[0;m    \e[0;m
\e[0;m        \e[48;5;160m            \e[0;m      \e[0;m
\e[0;m      \e[48;5;160m            \e[0;m        \e[0;m
\e[0;m    \e[48;5;160m            \e[0;m  \e[48;5;160m  \e[0;m      \e[0;m
\e[0;m  \e[48;5;160m            \e[0;m  \e[48;5;160m      \e[0;m    \e[0;m
\e[48;5;160m            \e[0;m  \e[48;5;160m          \e[0;m  \e[0;m
\e[48;5;160m          \e[0;m    \e[48;5;160m            \e[0;m
\e[48;5;160m            \e[0;m    \e[48;5;160m          \e[0;m
\e[0;m  \e[48;5;160m          \e[0;m  \e[48;5;160m            \e[0;m
\e[0;m    \e[48;5;160m      \e[0;m  \e[48;5;160m            \e[0;m  \e[0;m
\e[0;m      \e[48;5;160m  \e[0;m  \e[48;5;160m            \e[0;m    \e[0;m
\e[0;m        \e[48;5;160m            \e[0;m      \e[0;m
\e[0;m      \e[48;5;160m            \e[0;m        \e[0;m
\e[0;m    \e[48;5;160m            \e[0;m          \e[0;m
EOF
)

printf "$ANSI_ART\n"

# Output the generated version code to file.
echo "// The MIT License (MIT)" > version_code.h
echo "// " >> version_code.h
echo "// Copyright (c) $(date +"%Y") Insoft. All rights reserved." >> version_code.h
echo "// " >> version_code.h
echo "// Permission is hereby granted, free of charge, to any person obtaining a copy" >> version_code.h
echo "// of this software and associated documentation files (the "Software"), to deal" >> version_code.h
echo "// in the Software without restriction, including without limitation the rights" >> version_code.h
echo "// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell" >> version_code.h
echo "// copies of the Software, and to permit persons to whom the Software is" >> version_code.h
echo "// furnished to do so, subject to the following conditions:" >> version_code.h
echo "// " >> version_code.h
echo "// The above copyright notice and this permission notice shall be included in all" >> version_code.h
echo "// copies or substantial portions of the Software." >> version_code.h
echo "// " >> version_code.h
echo "// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR" >> version_code.h
echo "// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY," >> version_code.h
echo "// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE" >> version_code.h
echo "// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER" >> version_code.h
echo "// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM," >> version_code.h
echo "// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE" >> version_code.h
echo "// SOFTWARE." >> version_code.h
echo "" >> version_code.h

echo "#define COMMAND_NAME          \"$PROJECT_NAME\"" >> version_code.h
echo "#define VERSION               \"$(date +"%y.%m")\"" >> version_code.h
echo "#define BUNDLE_VERSION        \"$(date +"%Y%m%d")\"" >> version_code.h
echo "#define DATE                  \"$(date +"%Y %B %d")\"" >> version_code.h
echo "#define YEAR                  \"$(date +"%Y")\"" >> version_code.h
