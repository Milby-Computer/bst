Script "stack_bst_button_id_1012"

/*
# Name: button "StackMenu" of card "BST_Card" of stack "bst"
# ID:   button id 1012 of card id 1002 of stack "bst"
# Hash: ivpyimuhSqYYPdt2174XAw==
*/


on menuPick pItemName
   set the text of me to "Export mainstack..."
   if pItemName is not "Export mainstack..." then
      bstProcessStack pItemName
      if the result is empty then
         answer "BST exported mainstack" && pItemName
      else
         answer "BST could not export" && pItemName & lf & lf & the result
      end if
   end if
end menuPick


on mouseDown pButtonNumber
   local tStackList, tStacks
   --
   # altkey-mouseUp selection doesn't work on linux
   if the altkey is down or the controlkey is down then
      put the mainstacks into tStackList
   else
      put IDEUserMainstacks() into tStackList
   end if
   repeat for each line tStack in tStackList
      if the mode of stack tStack > 0 then
         put tStack & lf after tStacks
      end if
   end repeat
   delete char -1 of tStacks
   set the text of button "StackMenu" to "Export mainstack..." & lf & tStacks
end mouseDown


on mouseEnter
   set the hilite of me to true
end mouseEnter


on mouseLeave
   set the hilite of me to false
   set the text of me to "Export mainstack..."
end mouseLeave
