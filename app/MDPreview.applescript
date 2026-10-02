on open theFiles
	repeat with f in theFiles
		do shell script quoted form of "__MDPREVIEW_BIN__" & " " & quoted form of (POSIX path of f)
	end repeat
	tell application "iTerm2" to activate
end open

on run
	tell application "iTerm2" to activate
end run
