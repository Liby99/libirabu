-- Only the two entry points below are used. The caller supplies all user input
-- as property-list values, never as script source or command-line arguments.
use framework "Foundation"
use scripting additions

on mailIdentity()
    tell application id "com.apple.mail"
        set mailboxAddress to primary email
        if mailboxAddress is missing value or mailboxAddress is "" then return ""
        set mailboxAddress to extract address from mailboxAddress
        set displayName to ""
        try
            set matchingAccount to first account whose email addresses contains mailboxAddress
            set accountName to full name of matchingAccount
            if accountName is not missing value then set displayName to accountName
        end try
        return mailboxAddress & linefeed & displayName
    end tell
end mailIdentity

-- Coerce outside the Mail tell block, where "text" denotes rich text.
on isCalendarFile(attachedPath)
    if attachedPath is missing value then return true
    return (attachedPath as text) ends with "invite.ics"
end isCalendarFile

on attachCalendar(newDraft, calendarFile)
    tell application id "com.apple.mail"
        -- A signature may have its own attachments. Look for the new file,
        -- and check its name where Mail exposes the attachment's source URL.
        set initialCount to count of attachments of content of newDraft
        tell content of newDraft
            make new attachment with properties {file name:calendarFile} at after last paragraph
        end tell
        repeat 30 times
            if (count of attachments of content of newDraft) > initialCount then
                set attachedPath to missing value
                try
                    set attachedPath to file name of last attachment of content of newDraft
                end try
                if my isCalendarFile(attachedPath) then return true
            end if
            delay 0.1
        end repeat
    end tell
    return false
end attachCalendar

on composeInvitation(payloadPath)
    set payload to current application's NSDictionary's dictionaryWithContentsOfFile:payloadPath
    set guestEmails to (payload's objectForKey:"recipients") as list
    set draftSubject to (payload's objectForKey:"subject") as text
    set draftText to (payload's objectForKey:"body") as text
    set organizerEmail to (payload's objectForKey:"sender") as text
    set headingNumbers to (payload's objectForKey:"headings") as list
    set attachmentPath to (payload's objectForKey:"attachment") as text
    set calendarFile to (POSIX file attachmentPath) as alias

    tell application id "com.apple.mail"
        set newDraft to make new outgoing message with properties {visible:false, subject:draftSubject, content:draftText}
        try
            tell newDraft
                if organizerEmail is not "" then set sender to organizerEmail
                repeat with guestEmail in guestEmails
                    make new to recipient at end of to recipients with properties {address:(contents of guestEmail)}
                end repeat
            end tell
            -- Preserve readable paragraph breaks even if Mail is in plain text mode.
            try
                tell content of newDraft
                    set size of paragraph 1 to 18
                    repeat with headingIndex in headingNumbers
                        set font of paragraph (headingIndex as integer) to "HelveticaNeue-Bold"
                    end repeat
                end tell
            end try
            if not my attachCalendar(newDraft, calendarFile) then error number -1728
            set visible of newDraft to true
        on error errorText number errorNumber
            -- Only close the new, unexposed draft we just created.
            try
                if not (visible of newDraft) then close newDraft saving no
            end try
            error errorText number errorNumber
        end try
        activate
    end tell
    return "attached"
end composeInvitation

on run argv
    try
        if (count of argv) is 0 then return my mailIdentity()
        return my composeInvitation(item 1 of argv)
    on error errorText number errorNumber
        -- Never relay addresses, text or attachment paths in error messages.
        if errorNumber is -1743 or errorNumber is -1744 then return "denied"
        if errorNumber is -1712 then return "timeout"
        return "failed"
    end try
end run
