Script "stack_bst_button_id_1013"

/*
# Name: button "ImportOnChange" of card "BST_Card" of stack "bst"
# ID:   button id 1013 of card id 1002 of stack "bst"
# Hash: LM5Svi4vmvfGUYlhO10+gQ==
*/


on hiliteChanged
   bstScheduleWatch
end hiliteChanged


on mouseUp 
   hiliteChanged
end mouseUp
