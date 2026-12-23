Script "stack_bst_card_id_1002"

/*
# Name: card "BST_Card" of stack "bst"
# ID:   card id 1002 of stack "bst"
# Hash: QPfaI8+YdsnLrqH7/mE81Q==
*/


on preOpenStack
   // need to configure the line endings for mac text files to use LF
   if the platform is "MacOS" then set the textLineEndings to "lf"
   --
   // put the BST script in back
   insert the script of button "bstBackScript" into back
   --
   // ensure export is on if enabled
   send "hiliteChanged" to button "ExportOnSave"
   --
   // saved toplevel, set to palette on open, move to right of menubar
   resetLocation
end preOpenStack


on saveStackRequest
   set the style of stack "bst" to "topLevel"
   set the decorations of stack "bst" to "default"
   set the effective topLeft of this stack to (the right of stack "revMenubar"),\
         (the top of stack "revMenubar")
   set the text of button "StackMenu" to "Export mainstack..."
   pass saveStackRequest
end saveStackRequest


on resetLocation
   set the decorations of stack "bst" to empty
   set the style of stack "bst" to "palette"
   set the height of stack "bst" to 74
   set the topLeft of this stack to (the right of stack "revMenubar"),\
         (the top of stack "revMenubar")
end resetLocation
