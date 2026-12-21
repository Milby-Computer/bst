Script "stack_bst_button_id_1004"

/*
# Name: button "stackBehavior" of card "BST_Card" of stack "bst"
# ID:   button id 1004 of card id 1002 of stack "bst"
# Hash: 2c4SELG5WMt5qZeuM8M3vg==
*/


/*****************************************************************************
* MARK: getCommandLineInfo
*****************************************************************************/
function getCommandLineInfo
   local tArgs, tInArgs, tInfo, tRawArg, tSelfCommand, tSelfScript
   --
   put false into tInArgs
   --
   // Treat everything up to & including the first
   // ".{oxt{stack|script}|{livecode|hyperxtalk}[script]}" file
   // as the command for running the tool and
   // everything after it as the tool arguments
   put the commandName into tSelfCommand[1]
   repeat for each element tRawArg in the commandArguments
      --
      if tInArgs then
         put tRawArg into tArgs[1 + the number of elements in tArgs]
      else
         put tRawArg into tSelfCommand[1 + the number of elements in tSelfCommand]
         if tRawArg ends with ".oxtscript" or \
               tRawArg ends with ".oxtstack" or \
               tRawArg ends with ".hyperxtalkscript" or \
               tRawArg ends with ".hyperxtalk" or \
               tRawArg ends with ".livecodescript" or \
               tRawArg ends with ".livecode" then
            put tRawArg into tSelfScript
            put true into tInArgs
         end if
      end if
      --
   end repeat
   --
   put tSelfCommand into tInfo["self-command"]
   put tSelfScript into tInfo["self-script"]
   put tArgs into tInfo["args"]
   --
   return tInfo
end getCommandLineInfo
