#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p .build/module-cache
swiftc -parse-as-library -module-cache-path "$PWD/.build/module-cache" \
  Sources/QuotaBar/Quota.swift Sources/QuotaBar/AppServerClient.swift Sources/QuotaBar/FollowSettings.swift \
  Tests/QuotaBarTests/QuotaBarTests.swift -o .build/QuotaBarTests
.build/QuotaBarTests
