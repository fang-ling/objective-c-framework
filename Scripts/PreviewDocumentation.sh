#!/bin/bash

##===----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------===##
##
##  PreviewDocumentation.sh
##  objective-c-framework
##
##  Created by Fang Ling on 2026/9/27.
##
##  This file is part of the ObjectiveCFramework open source project
##
##  Copyright (c) 2026 Fang Ling <fangling@fangl.ing>
##  Licensed under GNU Lesser General Public License v3.0
##
##  See LICENSE for license information
##
##  SPDX-License-Identifier: LGPL-3.0-only
##
##===----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------===##

set -eou pipefail

FOLDER_PREFIX=$([[ "$(uname -s)" == "Darwin" ]] && echo "/tmp" || echo "/dev/shm")
SYMBOLS_FOLDER=$FOLDER_PREFIX"/symbol-graphs"
OUTPUT_FOLDER=$FOLDER_PREFIX"/docc"
DOCC=$([[ "$(uname -s)" == "Darwin" ]] && echo "xcrun docc" || echo "docc")

FRAMEWORK_NAME="ObjectiveCFramework"
HEADERS=(
  Sources/$FRAMEWORK_NAME/Includes/$FRAMEWORK_NAME/ObjectiveCAPI.h
  Sources/$FRAMEWORK_NAME/Includes/$FRAMEWORK_NAME/ObjectiveCObject.h
)

clang                                               \
    -extract-api                                    \
    --product-name=$FRAMEWORK_NAME                  \
    -o $SYMBOLS_FOLDER/$FRAMEWORK_NAME.symbols.json \
    -x objective-c-header                           \
    "${HEADERS[@]}"                                 \
    -ISources/$FRAMEWORK_NAME/Includes              \
    -I../c-framework/Sources/CFramework/Includes    \
    -I.

if [[ "$(uname -s)" == "Darwin" ]]; then
  $DOCC preview Sources/$FRAMEWORK_NAME/Documentation.docc -o $OUTPUT_FOLDER --additional-symbol-graph-dir $SYMBOLS_FOLDER
else
  $DOCC convert Sources/$FRAMEWORK_NAME/Documentation.docc -o $OUTPUT_FOLDER --additional-symbol-graph-dir $SYMBOLS_FOLDER

  echo "========================================"
  echo "Starting Local Preview Server"
  echo "    Address: http://"$(ip route get 1.1.1.1 | grep -oP '(?<=src\s)\d+(\.\d+){3}')"/documentation/nioframework"
  echo "========================================"

  python3 -m http.server 80 --directory $OUTPUT_FOLDER
fi
