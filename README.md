# Binary Stack Tracker (BST)

This tool is the successor to __Script Tracker__ which was my first tool
in this area.  That was designed to exclusively track the scripts and this
tool expands to also track the rest of the stack's content.

## User Interface

The stack is deployed without window decorations and pinned at the top of
the screen to the right of the menu bar.  The height is designed to match
having the icons hidden and DEV TOOLS open under the menu bar.  Hover over
each control for help text.

### Export (on save)

When this option is selected, any stack that has an existing BST export
will receive an export following a save of the stack.

### Import (on change)

When this option is selected, BST script folders will be watched and any
time a script is changed, it will trigger an import into the stack.
Folders get on the watch list in two ways: saving a stack with an
existing BST export, manually triggering a BST export (below).

### Export mainstack...

The menu contains all user main stacks. Holding down the alt/option key
when selecting the menu will include IDE stacks. Mode 0 stacks are not
shown in either case.  Selecting a stack will export to the default
location (beside the stack file) unless already configured to save
somewhere else. Stacks inside the `Applications` folder (e.g. something
in the IDE) will default to the `BST` folder on the desktop.
A custom property set is added that allows relocation of the export
folder location (see below).

## Stack Content

Each export works in two parts. The first generates an array representation
of the stack and exports the scripts during the traversal (covered below).
The second phase processes the array to export asset files (images, values
longer than 255 bytes) and finally saves a JSON representation of the stack.
The process also writes a hash of the stack file itself that is used to
check for changes/ensure the export matches the saved stack file.

There is a key for each stack and a key that specifies the mainstack. At
every level of the export there is a collection of sparse properties (values
are only listed if not the default) and any custom properties of the object
(there are lists for keys/sets to skip). Data is exported in the same
hierarchy as the stack except that shared groups are exported at the same
level as cards. Each card will reference shared/background groups without
replicating the entire group.

### bstSettings custom property set

* ExportPath - the default will create the folder beside the stack. Leaving
  it blank takes the default. An entry is taken to be an absolute path.
* SkipKeys - defaults to empty. Can set any keys from the default custom
  property set to drop from the export.
* SkipSets - defaults below. Any listed custom property set is dropped
  from the export. If Geometry Manager is not used, those are two sets
  that can be added since the IDE likes to add them in. Use `NONE` if you
  do not want any excluded.
  * cREVGeneral
  * bwmScriptTracker
  * SmartCrumbsVCW

## Scripts

The script piece of the tool is largely made from what was originally
__Script Tracker__ and uses much of the same code. The goal is to make all
of the scripts available for tracking of changes in a version control
system such as GitHub.

The basic process is to ensure that every time that a stack is saved that
a BST export is also performed before commiting the changes. The tool has
an option that will hook into the _SaveStackRequest_ message and perform
an export shortly after each save. The only caveat is that if you also
edit scripts externally you may need a second save to store imports in
the actual stack file.

Each script in the stack is exported as a valid `.livecodescript` file, 
but the stack is not modified to make it a behavior. The header of each
file includes a hash of the script stored in the exported file. On each
sync, the hash is used to determine if the script needs to be exported or 
if the file needs to be imported. If a conflict is detected, then the file
is left alone and a diff is written as part of the error. To force an
import, change the hash to "FORCE" (not case sensitive). To force an
export, disable the **Import** option temporarily and save (or trigger an
export).

The system is designed to be non-destructive, so the way to completely 
remove a file is to clear the script in the IDE and perform a sync. 
Deleting a file from the operating system and performing a sync will 
just regenerate the file. If you remove everything after the header, the 
file will get removed on the second sync (the first will import the 
blank script into the IDE, but not remove the file).

If planning to edit scripts outside of the IDE, then be sure to enable the
**Import** option. This will have BST monitor the script
folder(s) for changes to the files and automatically perform an import each time.

## GitHub Tracking Setup

1. Create a repository on GitHub for the project
1. Clone the empty repository to the development computer
1. Configure a **.gitignore** file to exclude log files:
   * `*.log`
1. Copy the latest version of the stack into the new repository
1. Open the stack in OXT-Beyond
1. Open **BST**
1. Select the stack in BST
1. _(Optional)_ Open the **Log** file to see results of the export
1. Stage and commit all of the files
1. Push changes to the remote (GitHub) repository
