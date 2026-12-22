Script "stack_bst_button_id_1011"

/*
# Name: button "ExportOnSave" of card "BST_Card" of stack "bst"
# ID:   button id 1011 of card id 1002 of stack "bst"
# Hash: AWsI7DdXqxnimzuKn5gHBQ==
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


on mouseUp 
   hiliteChanged
end mouseUp
