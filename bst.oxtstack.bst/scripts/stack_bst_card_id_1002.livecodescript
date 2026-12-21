Script "stack_bst_card_id_1002"

/*
# Name: card "BST_Card" of stack "bst"
# ID:   card id 1002 of stack "bst"
# Hash: Z/C2vIXDARAQRrYX45B70Q==
*/


on preOpenStack
   // need to configure the line endings for mac text files to use LF
   if the platform is "MacOS" then set the textLineEndings to "lf"
   --
   // put the BST script in back
   insert the script of button "bstBackScript" into back
end preOpenStack
