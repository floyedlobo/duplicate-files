# Find Large Duplicates

A bash utility to identify duplicate files above a specified size threshold on your filesystem.

## Features

- **Fast duplicate detection** using file size comparison (checksums optional)
- **Configurable size threshold** to focus on large files
- **Optional MD5 hash verification** for accurate duplicate identification (use `-c` flag)
- **Sorted results** showing the largest duplicates first
- **Top N results** display to keep output manageable

## Usage

```bash
./find_large_duplicates.sh [OPTIONS] [SEARCH_DIR] [MIN_SIZE]
```

### Options

- `-c, --checksum`: Include MD5 checksums in output (slower for large files)
- `-h, --help`: Display help message and exit

### Arguments

- `SEARCH_DIR` (optional): Directory to search in. Defaults to current directory (`.`)
- `MIN_SIZE` (optional): Minimum file size to consider (find format). Defaults to `+10G` (10 gigabytes or larger)

### Examples

```bash
# Search current directory for files 10GB or larger
./find_large_duplicates.sh

# Search /mnt/data for files 5GB or larger (with checksums)
./find_large_duplicates.sh -c /mnt/data +5G

# Search home directory for files 1GB or larger with checksums
./find_large_duplicates.sh --checksum ~ +1G

# Search /var for files 100MB or larger
./find_large_duplicates.sh /var +100M

# Display help
./find_large_duplicates.sh -h
```

## Size Format

The `MIN_SIZE` parameter uses the `find` command format:

- `+10G` - files larger than 10 gigabytes
- `+1G` - files larger than 1 gigabyte
- `+500M` - files larger than 500 megabytes
- `+100M` - files larger than 100 megabytes
- `+1M` - files larger than 1 megabyte

## Output

Without checksums (default - faster):
```
=== Duplicate File ===
Size: 15.50 GB
Filename: large_video.iso
Paths:
    /mnt/backup/large_video.iso
    /data/large_video.iso
```

With checksums (use `-c` or `--checksum` flag):
```
=== Duplicate File ===
Size: 15.50 GB
Filename: large_video.iso
Paths:
    /mnt/backup/large_video.iso [MD5: a1b2c3d4e5f6...]
    /data/large_video.iso [MD5: a1b2c3d4e5f6...]
```

## Requirements

- `find` command
- `md5sum` command
- `awk` command
- `sort` command

These are standard utilities available on most Linux systems.

## Notes

- By default, the script does **not** calculate MD5 checksums for faster execution. Use the `-c` or `--checksum` flag to enable them.
- When checksums are enabled, files with identical sizes but different contents are not considered duplicates.
- For very large files, MD5 calculation may take some time as it reads the entire file.
- The script displays the top 5 largest duplicate groups by default.

## License

MIT
