Script "stack_bst_card_id_1002"

/*
# Name: card "BST_Card" of stack "bst"
# ID:   card id 1002 of stack "bst"
# Hash: oTs0+ireQmZOHqjP02sZ+w==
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
   // watch for stacks being closed to remove from watch list
   revIDESubscribe "ideCloseStackRequest"
   --
   // saved toplevel, set to palette on open, move to right of menubar
   resetLocation
end preOpenStack


on ideCloseStackRequest pLongID
   local tStack
   --
   try
      lock messages
      put the mainstack of pLongID into tStack
      bstUnwatchStack tStack
      unlock messages
   end try
end ideCloseStackRequest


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


command bstDeferSetScript pObjectLongID, pScript
   try
      set the script of pObjectLongID to pScript
      put "Successfully set the script of" && pObjectLongID
   catch e
      put "Unable to set script of" && pObjectLongID
   end try
end bstDeferSetScript
