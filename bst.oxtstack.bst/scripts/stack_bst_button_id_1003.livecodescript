Script "stack_bst_button_id_1003"

/*
# Name: button "bstBackScript" of card "BST_Card" of stack "bst"
# ID:   button id 1003 of card id 1002 of stack "bst"
# Hash: QcN+Dy2vUKOZLQJWRdkuYQ==
*/


/*
Binary Stack Tracker (BST)

Each stack can set preferences:
- ExportPath: path where the BST folder is placed; empty places is beside the stack
- SkipSets: custom property sets to ignore; empty uses the default set; NONE will skip nothing
- SkipKeys: custom property key to ignore from the default set

Uses ".livecodescript" as extension for script exports since linting and syntax
highlighting currently only works for files with that extension
*/


//>CONSTANTS
constant kDefaultSettings = "bstDefaultSettings"
constant kDisableLog = (false)
constant kExtension = ".livecodescript"
constant kForceOff = (true)
constant kSettings = "bstSettings"
constant kSkipNothing = "NONE"

//>LOCALS
local sDesktopPath, sErrors, sExportPath, sInitialized, sLogFile
local sMessage, sMissingTemplates, sSkipKeys, sSkipSets, sStackPath
local sTemplatePropsA, sWatchedStacks



private function ____bstExport
end ____bstExport
on bstInitialize pReInitialize
   put the cSkipSets of this stack into sSkipSets
   put the cSkipKeys of this stack into sSkipKeys
   --
   if sInitialized is not true or pReInitialize is true then
      getTemplateProps
      --
      put specialFolderPath("desktop") & "/BST/" into sDesktopPath
      --
      ensureFolder sDesktopPath
      put true into sInitialized
   end if
end bstInitialize


on bstProcessStack pStack, pPath
   local tFileName, tStack
   --
   bstInitialize
   put sDesktopPath & "_export.log" into sLogFile
   --
   try
      lock messages
      put the long id of stack (pStack) into tStack
      put the long id of stack (the mainstack of tStack) into tStack
      unlock messages
   catch e
      if tStack is empty then put pStack into tStack
      _log "Cannot resolve mainstack for" && tStack & lf & e
      return "error:  cannot resolve mainstack"
      exit bstProcessStack
   end try
   try
      put the filename of tStack into tFileName
   end try
   if tFileName is empty then
      _log "Cannot process an unsaved stack:" && tStack
      return "error:  unsaved stack"
      exit bstProcessStack
   end if
   --
   set the itemDelimiter to slash
   if pPath is empty then
      put getBstPath(tStack) into pPath
   end if
   if char -1 of pPath is not "/" then put "/" after pPath
   --
   try
      exportStack tStack, pPath
   catch e
      _log "Error during export of" && tStack & lf & e
      return "error:  cannot export stack" & lf & e
      exit bstProcessStack
   end try
end bstProcessStack


private command exportStack pStackLongId, pPath
   local tDataA, tNewHash, tOldHash, tStackName
   --
   set the itemDelimiter to slash
   put the short name of pStackLongId into tStackName
   put tStackName into tDataA["#mainstack"]
   put item 1 to -2 of the filename of pStackLongId into sStackPath
   put pPath & (item -1 of the filename of pStackLongId) \
         & ".bst/" into pPath
   ensureFolder pPath
   put pPath into sExportPath
   --
   put sExportPath & "_export.log" into sLogFile
   delete file sLogFile -- clear log file
   _log "========================================"
   _log "Starting export"
   _log "-- Source:" && sStackPath
   _log "-- Destination:" && sExportPath
   _log lf
   _log pStackLongId
   --
   // use hash of stack file to see if an export is needed
   put url ("binfile:" & pPath & tStackName & ".md5") into tOldHash
   if char -2 to -1 of tOldHash is not "==" then
      put base64encode(tOldHash) into tOldHash
   end if
   _log "Old hash:" && tOldHash
   put base64md5(url ("binfile:" & the filename of pStackLongId)) into tNewHash
   if tOldHash is tNewHash then
      _log "Stack" && tStackName && "has not changed, skipping export"
      exit exportStack
   end if
   _log "New hash:" && tNewHash
   --
   // disable updates while doing an export
   bstScheduleWatch kForceOff
   --
   // capture list of existing exported scripts to detect extra files later
   ensureFolder pPath & "scripts/"
   put files(pPath & "scripts/") into tDataA["#oldscripts"]
   --
   getStackData tStackName, tDataA, pPath
   repeat for each line tSubstack in tDataA[tStackName]["#substacks"]
      getStackData tSubstack, tDataA, pPath
   end repeat
   --
   // remove any remaining scripts on the list (extras - no longer in stack)
   repeat for each line tFile in tDataA["#oldscripts"]
      delete file pPath & "scripts/" & tFile
   end repeat
   delete variable tDataA["#oldscripts"]
   --
   // since not doing any asset imports, just clear and re-export
   revDeleteFolder pPath & "assets"
   ensureFolder pPath & "assets/"
   processArray tDataA
   --
   exportStackJson tDataA, pPath
   put tNewHash into url ("binfile:" & pPath & tStackName & ".md5")
   --
   if sErrors is not empty then
      _log sErrors & lf
      put empty into sErrors
      answer "See" && sLogFile && "for error details."
   end if
   _log "Ending export"
   _log "========================================"
   --
   // when run from the IDE add the stack to the watch list
   if the environment is "development" then bstWatchStack tStackName
end exportStack


private command exportStackJson @xDataA, pPath
   local tFileName, tJson
   --
   put getJson(xDataA) into tJson
   --
   put pPath & xDataA["#mainstack"] & ".json" into tFileName
   put textEncode(tJson, "UTF-8") into url ("binfile:" & tFilename)
end exportStackJson


private command getStackData pStackName, @xDataA, pPath
   local tAddress, tObjectLongID, tObjectLongName, tStackLongID
   --
   //_log "getStackData" && pStackName
   put "stack" && _q(pStackName) into tStackLongID
   if pStackName is not xDataA["#mainstack"] then
      put " of stack" && _q(xDataA["#mainstack"]) after tStackLongID
   else
      put the substacks of tStackLongID into \
            xDataA[pStackName]["#substacks"]
   end if
   --
   // ensure group-editing mode is disabled
   // cardIDs are not properly returned if enabled
   try
      set the editBackground of stack pStackName to false
   end try
   --
   put pStackName into tAddress[1]
   getUniqueProps tStackLongID, xDataA, tAddress
   getPropertySets tStackLongID, xDataA, tAddress
   importExportScript pStackName, tStackLongID, tStackLongID, pPath
   filter xDataA["#oldscripts"] without the result
   put "childcontrols" into tAddress[2]
   --
   put tStackLongID into xDataA[pStackName]["longID"]
   put the backgroundIDs of tStackLongID into xDataA[pStackName]["backgroundIDs"]
   put the sharedGroupIDs of tStackLongID into xDataA[pStackName]["sharedGroupIDs"]
   put the cardIDs of tStackLongID into xDataA[pStackName]["cardIDs"]
   --
   // Manually build all long IDs so that the short stack name is used
   // and to ensure that references do not change based on whether a
   // card has been visited and which card is currently selected
   --
   // save background and shared group scripts and objects
   repeat for each line tObjectID in xDataA[pStackName]["sharedGroupIDs"]
      // background/shared groups can provide inconsistent long IDs
      // force a short version that does not use group/card
      put "bkgnd id" && tObjectID && "of" && tStackLongID into tObjectLongID
      put _longName(tObjectLongID, tStackLongID) into tObjectLongName
      put "bkgnd" into word 1 of tObjectLongName
      getUniqueProps tObjectLongID, xDataA, tAddress
      getPropertySets tObjectLongID, xDataA, tAddress
      importExportScript pStackName, tObjectLongID, tObjectLongName, pPath
      filter xDataA["#oldscripts"] without the result
      getChildControlData pStackName, xDataA, tObjectLongID, tObjectLongName, tAddress, pPath
   end repeat
   --
   // save card scripts and objects
   repeat for each line tObjectID in xDataA[pStackName]["cardIDs"]
      put "card id" && tObjectID && "of" && tStackLongID into tObjectLongID
      put _longName(tObjectLongID, tStackLongID) into tObjectLongName
      getUniqueProps tObjectLongID, xDataA, tAddress
      getPropertySets tObjectLongID, xDataA, tAddress
      importExportScript pStackName, tObjectLongID, tObjectLongName, pPath
      filter xDataA["#oldscripts"] without the result
      getChildControlData pStackName, xDataA, tObjectLongID, tObjectLongName, tAddress, pPath
   end repeat
end getStackData


private command getChildControlData pStackName, @xDataA, pObjectLongID, pObjectLongName, pAddress, pPath
   local tChildControlIDs, tControlLongID, tControlLongName, tIndex
   local tSharedGroupIDs, tStackLongID
   --
   try
      if the dgProps["Control Type"] of pObjectLongID is "Data Grid" then
         // do not export the automatically generated dgGrid groups and controls
         put "#data grid group" into xDataA[pAddress]["childcontrols"]
         exit getChildControlData
      end if
      --
      put the childControlIDs of pObjectLongID into tChildControlIDs
      if tChildControlIDs is empty then exit getChildControlData
   catch tError
      exit getChildControlData
   end try
   --
   //_log "getChildControlData" && pObjectLongID
   put xDataA[pStackName]["longID"] into tStackLongID
   put xDataA[pStackName]["sharedGroupIDs"] into tSharedGroupIDs
   --
   put item 2 of the extents of pAddress into tIndex
   put word 3 of pObjectLongID into pAddress[tIndex + 1]
   --
   if xDataA[pAddress]["customproperties"]["viewProp"] is not empty then
      // do not export data view group child controls
      put "#data view group" into xDataA[pAddress]["childcontrols"]
      exit getChildControlData
   end if
   --
   put "childcontrols" into pAddress[tIndex + 2]
   --
   repeat for each line tControlID in tChildControlIDs
      if tControlID is among the lines of tSharedGroupIDs then
         put "#shared group" into xDataA[pAddress][tControlID]
         next repeat
      end if
      put the abbreviated id of control id tControlID of tStackLongID && "of" \
            && pObjectLongID into tControlLongID
      put _longName(tControlLongID, pObjectLongName) into tControlLongName
      getUniqueProps tControlLongID, xDataA, pAddress
      getPropertySets tControlLongID, xDataA, pAddress
      importExportScript pStackName, tControlLongID, tControlLongName, pPath
      filter xDataA["#oldscripts"] without the result
      getChildControlData pStackName, xDataA, tControlLongID, tControlLongName, pAddress, pPath
   end repeat
end getChildControlData


private command importExportScript pStackName, pObjectLongID, pObjectLongName, pPath, pImportA
   local tFileName, tFullPathName, tHash, tHeader, tImportHash
   local tScript
   --
   try
      if pObjectLongID is empty then exit importExportScript
      if the script of pObjectLongID is empty then exit importExportScript
   catch e
      exit importExportScript
   end try
   --
   //_log "importExportScript" && pObjectLongID
   put the script of pObjectLongID into tScript
   put base64md5(tScript) into tHash
   --
   // generate file name
   put "stack_" & pStackName into tFileName
   if word 1 of pObjectLongID is not "stack" then
      put "_" & word 1 to 3 of pObjectLongID after tFileName
   end if
   put bstSanitizeFileName(tFileName) into tFileName
   put pPath & "scripts/" & tFileName & kExtension into tFullPathName
   --
   if importIsEnabled() then
      if pImportA is empty then put getScriptFile(tFullPathName) into pImportA
      put base64md5(pImportA["script"]) into tImportHash
      if pImportA["id"] is empty then
         // file missing, skip import
      else if (tImportHash is pImportA["hash"]) or (tImportHash is tHash) then
         if pImportA["import"] is true then
            // no actual change in the file (hash matches export)
            _log "File time stamp changed but no actual changes:" && pObjectLongID
         end if
      else if (tHash is not pImportA["hash"]) and (pImportA["hash"] is not "force") then
         // script file hash does not match stack script hash
         // changes made on both sides
         // skipping export so changes are not lost
         put "Changes made to script file and script in stack:" && pObjectLongID & lf after sErrors
         put DiffCompare(tScript,pImportA["script"],5) & lf after sErrors
         // need to return the file name so file is not deleted
         return tFileName & kExtension
         exit importExportScript
      else
         // changes in script file only
         _log "Importing script for:" && pObjectLongID
         put pImportA["script"] into tScript
         try
            set the script of pObjectLongID to tScript
         catch e
            _log "Unable to set script for" && pObjectLongID & "... retrying in 500 ms"
            send "bstDeferSetScript pObjectLongID, tScript" \
                  to this card in 500 milliseconds
         end try
         put base64md5(tScript) into tHash
      end if
   end if
   --
   // build file header
   put "Script" && _q(tFileName) & lf & lf into tHeader
   put "/*" & lf after tHeader
   put "# Name:" && pObjectLongName & lf after tHeader
   put "# ID:  " && pObjectLongID & lf after tHeader
   put "# Hash:" && tHash & lf after tHeader
   put "*/" & lf after tHeader
   --
   put tHeader & lf & lf before tScript
   --
   put textEncode(tScript, "UTF-8") into url ("binfile:" & tFullPathName)
   return tFileName & kExtension
end importExportScript


private command getUniqueProps pObject, @xDataA, pAddress
   local tControl, tIndex, tKeys, tKind, tLeft, tProps, tRight
   --
   //_log "getUniqueProps" && pObject
   put word 1 of pObject into tKind
   if tKind is "stack" then
      put the short name of pObject into tControl
   else
      put word 3 of pObject into tControl
      put item 2 of the extents of pAddress into tIndex
      put tControl into pAddress[tIndex + 1]
   end if
   --
   // getting properties of a colorPalette or toolbar crashes HyperXTalk
   // using a try block does not prevent the crash, so we skip it entirely
   if tKind is among the items of "colorPalette,toolbar" then
      put "%no properties%" into xDataA[pAddress]["properties"]
   else
      try
         put the properties of pObject into xDataA[pAddress]["properties"]
      catch e
         put "%no properties%" into xDataA[pAddress]["properties"]
      end try
   end if
   put sTemplatePropsA[tKind] into tProps
   --
   if tKind is "widget" then
      put the kind of pObject into xDataA[pAddress]["$kind"]
      //_log "exporting widget" && pObject & lf & xDataA[pAddress]["$kind"]
      // widgets without export code crash HyperXTalk, so we skip them
      if xDataA[pAddress]["$kind"] is not among the items of \
            "com.livecode.widget.colorSwatch,com.livecode.widget.gradientRampEditor," \
            & "com.livecode.widget.tile" then
         export pObject to array xDataA[pAddress]
      end if
      put the id of pObject into tProps["id"]
      put the rect of pObject into tProps["rect"]
      put the short name of pObject into tProps["name"]
      put the layer of pObject into tProps["layer"]
      put tProps into xDataA[pAddress]["properties"]
      put empty into tProps
   else if tKind is "field" and xDataA[pAddress]["properties"]["sharedText"] is false \
         and pAddress[3] is in xDataA[pAddress[1]]["sharedGroupIDs"] then
      getNonSharedText pObject, xDataA, pAddress
   else if tKind is "image" then
      put the paintCompression of pObject into xDataA[pAddress]["properties"]["paintCompression"]
   else if tProps is empty then
      _log tKind && "does not have property template"
      put true into sMissingTemplates[tKind]
   end if
   --
   // split fileName property into name and path
   // record path relative to the stack path
   if xDataA[pAddress]["properties"]["filename"] is not empty then
      put xDataA[pAddress]["properties"]["filename"] into tLeft
      put sStackPath into tRight
      set the itemDelimiter to slash
      repeat while item 1 of tLeft is item 1 of tRight
         delete item 1 of tLeft
         delete item 1 of tRight
      end repeat
      put item -1 of tLeft into xDataA[pAddress]["properties"]["filename"]
      put item 1 to -2 of tLeft into xDataA[pAddress]["properties"]["filepath"]
   end if
   --
   put the keys of xDataA[pAddress]["properties"] into tKeys
   repeat for each line l in tKeys
      if xDataA[pAddress]["properties"][l] is tProps[l] then
         delete variable xDataA[pAddress]["properties"][l]
      end if
   end repeat
   // HXT added `markdownText` but it duplicates data already captured
   // Removing the key and only keeping the `htmltext` export
   delete variable xDataA[pAddress]["properties"]["markdownText"]
   --
   try
      put the name of pObject into xDataA[pAddress]["#name"]
   catch e
      put tKind && tControl into xDataA[pAddress]["#name"]
      _log "error getting name for" && pObject && ":" && e
   end try
end getUniqueProps


private command getNonSharedText pObject, @xDataA, pAddress
   local tCardIds, tControl
   --
   put xDataA[pAddress[1]]["cardIDs"] into tCardIds
   repeat for each line tCardId in tCardIds
      put "control id" && word 3 of pObject && "of card id" && tCardId && \
            "of stack" && _q(pAddress[1]) into tControl
      try
         put the htmltext of tControl into \
               xDataA[pAddress]["properties"]["htmlText"][tCardId]
      catch e
         _log "error getting nonsharedtext for" && pObject & lf & e
      end try
   end repeat
end getNonSharedText


private command getPropertySets pObject, @xDataA, pAddress
   local tControl, tIndex
   --
   //_log "getPropertySets" && pObject
   if word 1 of pObject is "stack" then
      put the short name of pObject into tControl
   else
      put word 3 of pObject into tControl
      put item 2 of the extents of pAddress into tIndex
      put tControl into pAddress[tIndex + 1]
   end if
   --
   try
      repeat for each line l in the custompropertysets of pObject
         // line 1 is "cREVGeneral", this is to catch the "cREVGeneral[...]" entries
         if l begins with line 1 of sSkipSets then next repeat
         if l is among the lines of sSkipSets then next repeat
         put the customproperties[l] of pObject into \
               xDataA[pAddress]["custompropertysets"][l]
      end repeat
      --
      put the customproperties of pObject into xDataA[pAddress]["customproperties"]
      if xDataA[pAddress]["customproperties"] is empty then
         delete variable xDataA[pAddress]["customproperties"]
      else
         repeat for each key l in xDataA[pAddress]["customproperties"]
            if l is among the lines of sSkipKeys then
               delete variable xDataA[pAddress]["customproperties"][l]
            end if
         end repeat
      end if
   catch e
      _log "error getting customproperties for" && pObject & lf & e
   end try
end getPropertySets


private command processArray @xDataA
   local tKeys, tLevel, tObject, tPath
   --
   if xDataA is not an array then exit processArray
   --
   set the caseSensitive to true
   put 1 into tLevel
   put the keys of xDataA into tKeys[tLevel]
   sort tKeys[tLevel]
   repeat until tLevel is 0
      put line 1 of tKeys[tLevel] into tPath[tLevel]
      delete line 1 of tKeys[tLevel]
      if xDataA[tPath] is an array then
         if xDataA[tPath]["#name"] is not empty then
            put xDataA[tPath]["#name"] into tObject[tLevel]
         else
            put tObject[tLevel-1] into tObject[tLevel]
         end if
         add 1 to tLevel
         put the keys of xDataA[tPath] into tKeys[tLevel]
         sort tKeys[tLevel]
      else
         processKey xDataA, tPath, tObject[tLevel-1]
         if tKeys[tLevel] is empty then
            delete variable tKeys[tLevel]
            delete variable tPath[tLevel]
            delete variable tObject[tLevel]
            subtract 1 from tLevel
         end if
      end if
   end repeat
end processArray


private command processKey @xDataA, pPath, pObject
   local tExtension, tFileName, tIsImageText, tKey, tProp
   --
   repeat for each element tElement in pPath
      if tElement is in "childcontrols,$state,properties" then next repeat
      put tElement & "_" after tFileName
   end repeat
   delete char -1 of tFileName
   put bstSanitizeFileName(tFileName) into tFileName
   put item 2 of the extents of pPath into tKey
   put pPath[tKey] into tProp
   if tProp is an integer then put pPath[tKey-1] into tProp
   put (word 1 of pObject is "image") and (tProp is "text") into tIsImageText
   --
   if len(xDataA[pPath]) > 256 or tIsImageText then
      if tIsImageText then
         put "paintCompression" into pPath[tKey]
         put xDataA[pPath] into tExtension
         delete variable xDataA[pPath]
         put tProp into pPath[tKey]
         if tExtension is empty then put "image" into tExtension
         put "assets/" & tFilename & "." & tExtension into tFileName
         put xDataA[pPath] into url ("binfile:" & sExportPath & tFileName)
      else if tProp is among the items of "htmltext,text,svg path" then
         put "assets/" & tFilename & ".txt" into tFileName
         put textEncode(xDataA[pPath], "UTF-8") into url ("binfile:" & sExportPath & tFileName)
      else
         put "assets/" & tFilename & ".bin" into tFileName
         put xDataA[pPath] into url ("binfile:" & sExportPath & tFileName)
      end if
      put "%file%:" && tFileName into xDataA[pPath]
   end if
end processKey


private function getSettings pStack
   local tDefaultSettingsA, tSettingsA, tUpdate
   --
   put false into tUpdate
   put the customProperties[kSettings] of pStack into tSettingsA
   put the customProperties[kDefaultSettings] of this stack into tDefaultSettingsA
   repeat for each key tKey in tDefaultSettingsA
      if tKey is among the keys of tSettingsA then next repeat
      put tDefaultSettingsA[tKey] into tSettingsA[tKey]
      put true into tUpdate
   end repeat
   if tUpdate then
      set the customProperties[kSettings] of pStack to tSettingsA
   end if
   if tSettingsA["SkipSets"] is not empty then
      put tSettingsA["SkipSets"] into sSkipSets
      if sSkipSets is kSkipNothing then put empty into sSkipSets
   end if
   if tSettingsA["SkipKeys"] is not empty then
      put tSettingsA["SkipKeys"] into sSkipKeys
      if sSkipKeys is kSkipNothing then put empty into sSkipKeys
   end if
   return tSettingsA
end getSettings


private command getTemplateProps
   put the properties of the templateAudioClip into sTemplatePropsA["audioclip"]
   put the properties of the templateButton into sTemplatePropsA["button"]
   put the properties of the templateCard into sTemplatePropsA["card"]
   put the properties of the templateField into sTemplatePropsA["field"]
   put the properties of the templateGraphic into sTemplatePropsA["graphic"]
   put the properties of the templateGroup into sTemplatePropsA["group"]
   put the properties of the templateGroup into sTemplatePropsA["bkgnd"]
   put the properties of the templateImage into sTemplatePropsA["image"]
   put the properties of the templateScrollbar into sTemplatePropsA["scrollbar"]
   put the properties of the templateStack into sTemplatePropsA["stack"]
   -- the following templates crash LiveCode and HyperXTalk
   if getIDE() is "OpenXTalk" then
      put the properties of the templateEPS into sTemplatePropsA["eps"]
      put the properties of the templatePlayer into sTemplatePropsA["player"]
      put the properties of the templateVideoClip into sTemplatePropsA["videoclip"]
   end if
end getTemplateProps



private function ____bstImport
end ____bstImport
private function importIsEnabled
   return (the hilited of button "ImportOnChange")
end importIsEnabled


command bstScheduleWatch pForceOff
   if (pForceOff is not kForceOff) and importIsEnabled() and \
         (the number of lines in the keys of sWatchedStacks > 0) then
      send "bstWatchFolders" to me in 1000 millisecs
      put the result into sMessage
   else
      // Cancel any queued message
      if sMessage is not empty then
         cancel sMessage
         put empty into sMessage
      end if
   end if
   --
   // prevent a stray "the result" looking like a failed export
   return empty
end bstScheduleWatch


command bstWatchStack pMainStack
   local tPath, tStackLongId
   --
   set the itemDelimiter to slash
   put the long id of stack (pMainStack) into tStackLongId
   put the long id of stack (the mainstack of tStackLongId) into tStackLongId
   put getBstPath(tStackLongId) & (item -1 of the filename of tStackLongId) \
         & ".bst/scripts/" into tPath
   put tPath into sWatchedStacks[pMainStack]["folder"]
   storeFileList pMainStack
   bstScheduleWatch
end bstWatchStack


command bstUnwatchStack pMainStack
   delete variable sWatchedStacks[pMainStack]
end bstUnwatchStack


command bstWatchFolders
   local tDetailedFiles, tHash, tPath
   --
   // Make sure there are not additional messages queued
   if sMessage is not empty then
      cancel sMessage
      put empty into sMessage
   end if
   --
   repeat for each key tMainStack in sWatchedStacks
      put sWatchedStacks[tMainStack]["folder"] into tPath
      put files(tPath,"detailed") into tDetailedFiles
      put base64md5(tDetailedFiles) into tHash
      if tHash is not sWatchedStacks[tMainStack]["hash"] then
         bstImportScripts tMainstack, tDetailedFiles
      end if
   end repeat
   --
   bstScheduleWatch
end bstWatchFolders


command bstImportScripts pMainStack, pDetailedFiles
   local tFile, tImportA, tPath, tTime
   --
   // make sure watch is not scheduled
   bstScheduleWatch kForceOff
   --
   set the itemDelimiter to slash
   put item 1 to -2 of sWatchedStacks[pMainStack]["folder"] into tPath
   if char -1 of tPath is not "/" then put "/" after tPath
   put tPath & "_import.log" into sLogFile
   --
   set the itemDelimiter to comma
   filter pDetailedFiles with "stack*"
   repeat for each line tLine in pDetailedFiles
      put item 1 of tLine into tFile
      put item 5 of tLine into tTime
      if tTime > sWatchedStacks[pMainStack]["files"][tFile] then
         put getScriptFile(sWatchedStacks[pMainStack]["folder"] & tFile) into tImportA
         put true into tImportA["import"]
         importExportScript tImportA["stack"], tImportA["id"], tImportA["name"], \
               tPath, tImportA
      end if
   end repeat
   --
   if sErrors is not empty then
      _log sErrors & lf
      put empty into sErrors
      answer "See" && sLogFile && "for error details."
   end if
   --
   storeFileList pMainStack
end bstImportScripts


private command storeFileList pMainStack
   local tDetailedFiles, tFile, tTime
   --
   delete variable sWatchedStacks[pMainStack]["files"]
   put files(sWatchedStacks[pMainStack]["folder"],"detailed") into tDetailedFiles
   put base64md5(tDetailedFiles) into sWatchedStacks[pMainStack]["hash"]
   filter tDetailedFiles with "stack*"
   repeat for each line tLine in tDetailedFiles
      put item 1 of tLine into tFile
      put item 5 of tLine into tTime
      put tTime into sWatchedStacks[pMainStack]["files"][tFile]
   end repeat
end storeFileList


private function getScriptFile pFullPathName
   local tFile, tImportA
   --
   put textDecode(url ("binfile:" & pFullPathName), "UTF-8") into tFile
   put char 9 to -1 of line 4 of tFile into tImportA["name"]
   put char 9 to -1 of line 5 of tFile into tImportA["id"]
   put char 9 to -1 of line 6 of tFile into tImportA["hash"]
   // delete header to ensure script matches exactly
   delete line 1 to 9 of tFile
   put tFile into tImportA["script"]
   --
   if word -5 of tImportA["name"] is "stack" then
      put char 2 to -2 of word -4 of tImportA["name"] into tImportA["stack"]
   else
      put char 2 to -2 of word -1 of tImportA["name"] into tImportA["stack"]
   end if
   --
   return tImportA
end getScriptFile



private function ____json
end ____json

# figure out the json handler to use
private function getJson pData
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


# pretty output for OXT
private function getPrettyJson pData, pIndentSize
   local tFormatted, tIndent, tSpace
   local tInEscape = "false"
   local tInString = "false"
   --
   if pIndentSize is not an integer or pIndentSize > 10 then put 3 into pIndentSize
   --
   repeat for pIndentSize
      put space after tSpace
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
            put tSpace after tIndent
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
            // fall through to default
         default
            put tPoint after tFormatted
      end switch
   end repeat
   --
   return tFormatted
end getPrettyJson


# figure out which engine being used
private function getIde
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



private function ____utilities
end ____utilities

# generate rugged long name
private function _longName pObjectLongID, pParentLongName
   try
      return (the abbreviated name of pObjectLongID) && "of" && pParentLongName
   catch e
      return pObjectLongID
   end try
end _longName


private function _q pText
   return quote & pText & quote
end _q


private command _log pText
   local tText
   --
   if kDisableLog is true then exit _log
   --
   put the long time & " - " & line 1 of pText & lf after url ("file:" & sLogFile)
   delete line 1 of pText
   if pText is empty then exit _log
   --
   repeat for each line tLine in pText
      put "   " & tLine & lf after tText
   end repeat
   put tText after url ("file:" & sLogFile)
end _log


private function base64md5 pData
   return base64encode(messageDigest(pData, "MD5"))
end base64md5


private function getBstPath pStackLongId
   local tPath, tSettingsA
   --
   set the itemDelimiter to slash
   put getSettings(pStackLongId) into tSettingsA
   if tSettingsA["ExportPath"] is empty then
      put item 1 to -2 of the filename of pStackLongId into tPath
      if item 2 of tPath is "Applications" then
         put sDesktopPath into tPath
      end if
   else
      put tSettingsA["ExportPath"] into tPath
   end if
   if char -1 of tPath is not "/" then put "/" after tPath
   return tPath
end getBstPath


# external function used to determine if an export folder exists
function bstExportFolder pStackLongId
   local tPath
   --
   set the itemDelimiter to slash
   put getBstPath(pStackLongId) into tPath
   put tPath & (item -1 of the filename of pStackLongId) \
         & ".bst/" into tPath
   return tPath
end bstExportFolder



private function ____fileFunctions
end ____fileFunctions

# make sure an entire folder path exists
private command ensureFolder pFolder
   set the itemDelimiter to slash
   repeat with x = 2 to the number of items of pFolder
      if there is no folder item 1 to x of pFolder then
         create folder (item 1 to x of pFolder)
      end if
   end repeat
end ensureFolder


private function bstSanitizeFileName pFileName, pReplacement
   local tCleanName
   --
   // Default to removing invalid characters if no replacement is passed
   if pReplacement is empty then put "" into pReplacement
   --
   // Remove standard illegal file system characters: \ / : * ? " < > |
   put replaceText(pFileName, "[\\/:*?"&quote&"<>|]", pReplacement) into tCleanName
   --
   // Change spaces to underscore
   replace space with "_" in tCleanName
   --
   // Remove non-printable ASCII control characters (0-31)
   put replaceText(tCleanName, "[\x00-\x1F]", "") into tCleanName
   --
   // Trim leading/trailing spaces and trailing periods (invalid in Windows)
   put replaceText(tCleanName, "^[ .]+|[ .]+$", "") into tCleanName
   --
   // Fallback if the entire string was wiped out
   if tCleanName is empty then put "untitled" into tCleanName
   --
   return tCleanName
end bstSanitizeFileName


# Delete a folder with contents
private command revDeleteFolder pSrcFolder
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


# Convert path from unix to windows
private function revWindowsFromUnixPath pUnixPath
   replace "/" with "\" in pUnixPath
   return pUnixPath
end revWindowsFromUnixPath


private command revSetWindowsShellCommand
   if the platform is not "Win32" then exit revSetWindowsShellCommand
   set the hideConsoleWindows to true
   set the shellCommand to $COMSPEC
end revSetWindowsShellCommand
