Script "stack_bst_button_id_1004"

/*
# Name: button "stackBehavior" of card id 1002 of stack "bst"
# ID:   button id 1004 of card id 1002 of stack "bst"
# Hash: JP3srPoxl8233O3DmDUF7Q==
*/


function _q pText
   return quote & pText & quote
end _q

function getJson pData
   switch getIde()
      case "HyperXTalk"
         return JSONStringify(pData, empty, true)
         break
      case "OpenXTalk"
         return getPrettyJson(jsonEncode(pData, empty, "marks"))
         break
      case "LiveCode"
         return jsonEncodeForDisplay(pData)
         break
   end switch
end getJson

function getPrettyJson pData, pIndentSize
   local tFormatted, tIndent, kSpace
   local tInString = false, tInEscape = false
   --
   if pIndentSize is not an integer or pIndentSize > 10 then put 3 into pIndentSize
   --
   repeat for pIndentSize
      put space after kSpace
   end repeat
   --
   repeat for each codepoint tPoint in pData
      if tInString then
         put tPoint after tFormatted
         if tInEscape then
            put false into tInEscape
         else if tPoint is "\" then
            put true into tInEscape
         else if tPoint is quote then
            put false into tInString
         end if
         next repeat
      end if
      --
      switch tPoint
         case "{"
         case "["
            put kSpace after tIndent
            put tPoint & lf & tIndent after tFormatted
            break
         case "}"
         case "]"
            delete char - pIndentSize to - 1 of tIndent
            put lf & tIndent & tPoint after tFormatted
            break
         case comma
            put comma & lf & tIndent after tFormatted
            break
         case quote
            put true into tInString
            -- fall through to default
         default
            put tPoint after tFormatted
      end switch
   end repeat
   --
   return tFormatted
end getPrettyJson

function getIde
   local tHome
   --
   try
      put the long name of stack "home" into tHome
   catch e
      put the commandName into tHome
   end try
   --
   if tHome contains "hyperx" then
      return "HyperXTalk"
   else if tHome contains "oxt" then
      return "OpenXTalk"
   else if tHome contains "livecode" then
      return "LiveCode"
   else
      return "unknown"
   end if
end getIde

command ensureFolder pFolder
   set the itemDelimiter to slash
   repeat with x = 2 to the number of items of pFolder
      if there is no folder item 1 to x of pFolder then
         create folder (item 1 to x of pFolder)
      end if
   end repeat
end ensureFolder

function bstSanitizeFileName pFileName, pReplacement
   local tCleanName
   
   -- Default to removing invalid characters if no replacement is passed
   if pReplacement is empty then put "" into pReplacement
   
   -- Remove standard illegal file system characters: \ / : * ? " < > |
   put replaceText(pFileName, "[\\/:*?"&quote&"<>|]", pReplacement) into tCleanName
   
   -- Change spaces to underscore
   replace space with "_" in tCleanName
   
   -- Remove non-printable ASCII control characters (0-31)
   put replaceText(tCleanName, "[\x00-\x1F]", "") into tCleanName
   
   -- Trim leading/trailing spaces and trailing periods (invalid in Windows)
   put replaceText(tCleanName, "^[ .]+|[ .]+$", "") into tCleanName
   
   -- Fallback if the entire string was wiped out
   if tCleanName is empty then put "untitled" into tCleanName
   
   return tCleanName
end bstSanitizeFileName

/*****************************************************************************
* MARK: revDeleteFolder / revWindowsFromUnixPath / revSetWindowsShellCommand
*****************************************************************************/

on revDeleteFolder pSrcFolder
   set the itemdelimiter to "."
   if the platform is "Win32" then
      revSetWindowsShellCommand
      -- check for Win 2000, XP, Vista
      if item 1 of (word 2 of the systemVersion) >= "5" then
         get shell ("rmdir /s /q" && revWindowsFromUnixPath(quote&pSrcFolder&quote))
      else
         get shell ("deltree /Y" && revWindowsFromUnixPath(quote&pSrcFolder&quote))
      end if
   else
      get shell ("rm -rf" && quote&pSrcFolder&quote)
   end if
   return the result
end revDeleteFolder

function revWindowsFromUnixPath pUnixPath
   replace "/" with "\" in pUnixPath
   return pUnixPath
end revWindowsFromUnixPath

on revSetWindowsShellCommand
   if the platform is not "Win32" then exit revSetWindowsShellCommand
   set the hideConsoleWindows to true
   set the shellCommand to $COMSPEC
end revSetWindowsShellCommand

/*****************************************************************************
* MARK: getCommandLineInfo
*****************************************************************************/

function getCommandLineInfo
   local tRawArg, tSelfCommand, tSelfScript, tInArgs, tArgs
   --
   put false into tInArgs
   --
   // Treat everything up to & including the first
   // ".{livecode|hyperxtalk|oxtstack}[script]" file 
   // as the command for running the tool and
   // everything after it as the tool arguments
   put the commandName into tSelfCommand[1]
   repeat for each element tRawArg in the commandArguments
      --
      if tInArgs then
         put tRawArg into tArgs[1 + the number of elements in tArgs]
      else
         put tRawArg into tSelfCommand[1 + the number of elements in tSelfCommand]
         if tRawArg ends with ".oxtstackscript" or \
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
   local tInfo
   put tSelfCommand into tInfo["self-command"]
   put tSelfScript into tInfo["self-script"]
   put tArgs into tInfo["args"]
   --
   return tInfo
end getCommandLineInfo

