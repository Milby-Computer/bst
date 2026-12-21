Script "stack_bst_widget_id_1005"

/*
# Name: widget "ExportOnSave" of group "ExportOnSaveGroup" of card "BST_Card" of stack "bst"
# ID:   widget id 1005 of group id 1008 of card id 1002 of stack "bst"
# Hash: ms8aIFZ6Ufe43TBavfJxOQ==
*/


on hiliteChanged
   if the hilited of me then
      // turn on export on save
      insert the script of button "bstSaveFrontScript" into front
   else
      // turn off export on save
      remove the script of button "bstSaveFrontScript" from front
   end if
end hiliteChanged
