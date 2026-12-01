
#!/usr/bin/env bash

set -euo pipefail

DIR="${1:-.}"
QMLDIR="$DIR/qmldir"

echo "# Auto-generated qmldir" > "$QMLDIR"

find "$DIR" -maxdepth 1 -type f -name '*.qml' | sort | while read -r file; do
    name="$(basename "$file" .qml)"

    # Skip files starting with lowercase (non-component QML files)
    [[ "$name" =~ ^[A-Z] ]] || continue

    echo "$name $name.qml" >> "$QMLDIR"
done

echo "Generated: $QMLDIR"
