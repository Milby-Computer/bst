Script "stack_bst_card_id_1002"

/*
# Name: card "BST_Card" of stack "bst"
# ID:   card id 1002 of stack "bst"
# Hash: J3Z7Zos4H848eEe1gUlTXg==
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
   // get changes to the active stack to enable starting a BST export
   revIDESubscribe "ideActiveStacksChanged"
   --
   // saved toplevel, set to palette on open, move to right of menubar
   resetLocation
end preOpenStack


on ideActiveStacksChanged
   local tMainStack
   try
      put the mainstack of stack revIDEGetPreference("IDEActiveStack") into tMainStack
      if tMainStack begins with "rev" then put "bst" into tMainStack
      set the text of field "activeStack" to tMainStack
   end try
end ideActiveStacksChanged


on saveStackRequest
   set the style of stack "bst" to "topLevel"
   set the decorations of stack "bst" to "default"
   set the effective topLeft of this stack to (the right of stack "revMenubar"),\
         (the top of stack "revMenubar")
   set the text of button "StackMenu" to empty
   pass saveStackRequest
end saveStackRequest


on resetLocation
   set the decorations of stack "bst" to empty
   set the style of stack "bst" to "palette"
   set the height of stack "bst" to 74
   set the topLeft of this stack to (the right of stack "revMenubar"),\
         (the top of stack "revMenubar")
end resetLocation
