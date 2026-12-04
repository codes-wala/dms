
#!/bin/bash

for folder in */; do
    [ -d "$folder" ] || continue
    touch "${folder}file.txt"
    echo "Created: ${folder}file.txt"
done

echo "All file.txt files created successfully!"
