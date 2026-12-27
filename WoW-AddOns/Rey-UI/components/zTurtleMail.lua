-- zTurtleMail.lua
-- TurtleMail integrated into zUI as a component.
-- TurtleMail by shirsig / sica, maintained at github.com/prodigeomix. Credits to the original authors.
--
-- The TurtleMail code itself lives in libs/TurtleMail and loads as normal files (see the .toc lines) because it hooks
-- global functions and uses global saved variables. This component only switches it on,
-- so it can be disabled like any other zUI component.

-- the XML creates these two frames at load time; keep them hidden unless the component runs
if MailFrameTab3 then MailFrameTab3:Hide() end
if SendMailCODAllButton then SendMailCODAllButton:Hide() end

zUI:RegisterComponent("zTurtleMail", function ()
	TurtleMail.start()
end)
