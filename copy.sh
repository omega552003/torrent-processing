#! /bin/bash
# This script must be in the completed torrents folder.
ROOTDIR=[ABSOLUTE PATH TO COMPLETED TORRENTS]
MOVIES=[ABSOLUTE PATH TO MOVIE FOLDER]
TV=[ABSOLUTE PATH TO TV FOLDER]
me=$(basename "$0") # What is this file's name?
eval files=($(ls -1 -t -Q)) # List directory newest first and make ls' output a usable array.

process()
{
  if [ ! -d "$DESTINATION" ]; then # Check if the destination folder doesn't exsist.
    mkdir -p "$DESTINATION" # If not, make it.
  fi
  echo "Made folder: " "$DESTINATION"

  # Extract or Copy files
  if ls $SRCDIR/*.rar 1> /dev/null 2>&1; then # Is the Torrent compressed?
    echo "Extracting" "$SRCDIR" "to " "$DESTINATION"
    "$ROOTDIR"/7zz e -o"$DESTINATION" $SRCDIR/*.rar # Extract Torrent contents to destination.
  elif [[ ! -d "$SRCDIR" ]]; then # Is the Torrent a file or directory?
    echo "Copying " "$SRCDIR" "to " "$DESTINATION"
    rsync -r --info=progress2 "$SRCDIR" "$DESTINATION" # If it's a file copy it to the destination.
    echo "Completed."
  else
    echo "Copying " "$SRCDIR" "to " "$DESTINATION"
    rsync -r --info=progress2 "$SRCDIR/" "$DESTINATION" # If it's a folder copy its contents to the destination.
    echo "Completed."
  fi
  chown -R [USER]:[GROUP] "$DESTINATION" # Change the owner of the destination
  chmod -R [###] "$DESTINATION" # Change the permissions of the destination
  echo "Permissions set for " "$DESTINATION"
}

# Logic for extracting information from Torrent name.
for torrent in "${files[@]}"; do
    if [ "$torrent" = "$me" ]; then # Check if this file is itself
        touch $me # Update the time of this file so that it will be after newer unprocessed files and before older processed files.
    break
    elif [[ "$torrent" =~ \.[S][0-9]{2}[E][0-9]{2,3}\. ]]; then # Is this an episodic show?
        title=$(echo "$torrent" | awk -F".[S][0-9]{2}[E][0-9]{2,3}." '{print $1}') # Extract title information.
        season=$(echo "$torrent" | grep -oE '\.[S][0-9]{2}' | grep -oE '[0-9]{2}') # Extract Season number.
        year=$(echo "$title" | grep -oE '[0-9]{4}') # Extract Series year if needed.
        title=$(echo "$title" | awk -F".[0-9]{4}" '{print $1}' | sed 's/\./\ /g') # Drop Season information from Title and replace '.' with spaces.
        # Format destination path.
        if [ -n "$year" ]; then
            DESTINATION="$TV/$title ($year)/Season $season"
        else
            DESTINATION="$TV/$title/Season $season"
        fi
    elif [[ "$torrent" =~ \.[0,1,2,4,6,7,8]{3,4}[p]\. ]]; then
        title=$(echo "$torrent" | awk -F".[0,1,2,4,6,7,8]{3,4}[p]" '{print $1}')
        year=$(echo "$title" | grep -oE '[0-9]{4}') # Extract Movie's year.
        title=$(echo "$title" | awk -F".[0-9]{4}" '{print $1}' | sed 's/\./\ /g') # Drop Season information from Title and replace '.' with spaces.
        DESTINATION="$MOVIES/$title ($year)" # Format destination path.
    fi
    SRCDIR="$ROOTDIR/$torrent" # Format source path.
    process
done
