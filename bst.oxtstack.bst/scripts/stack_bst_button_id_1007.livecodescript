Script "stack_bst_button_id_1007"

/*
# Name: button "bstSaveFrontScript" of card "BST_Card" of stack "bst"
# ID:   button id 1007 of card id 1002 of stack "bst"
# Hash: ydVFt6YV7sS9r7R9mqO+SQ==
*/


on SaveStackRequest
   local tStack, tFolder
   put word -2 to -1 of the long name of the target into tStack
   put the long id of tStack into tStack
   put bstExportFolder(tStack) into tFolder
   if there is a folder tFolder then
      // stack has existing BST export, schedule update
      send "bstProcessStack" && tStack to me in 200 milliseconds
   end if
   if the short name of tStack is "bst" then
      send "resetLocation" to me in 800 milliseconds
   end if
   pass SaveStackRequest
end SaveStackRequest
