# Code Ninjas BC student PC allowed sites

`allowed-sites.txt` is the list of websites the CREATE account can open in Chrome on every Code Ninjas BC student PC.

## How it works

Every student PC downloads this file about every 15 minutes, from

https://raw.githubusercontent.com/codeninjasbcsystems/student-pc-sites/main/allowed-sites.txt

and uses it as CREATE's allowed sites list. A PC where a student is signed in picks up a change within about 20 minutes. Other PCs pick it up the next time someone signs in to CREATE. No USB visit is needed.

## How to add or remove a site

1. Open [allowed-sites.txt](allowed-sites.txt) and click the pencil (Edit) button.
2. Add or remove one site per line. The rules are at the top of the file:
   * `example.com` allows example.com and every address that ends in .example.com
   * `example.com/some/page` allows only that part of the site
   * `appname://*` lets a website open that app (for example `unityhub://*`)
   * anything after `#` is a note
3. Click **Commit changes**, add a short note about what you changed, and click **Commit changes** again.

## Safety checks on the PCs

* A line that is not a website address is skipped.
* If the file has fewer than 5 good lines, or cannot be downloaded, every PC keeps its last good list.
* Each PC writes every change, and any problem, to `C:\ProgramData\CodeNinjasBC\Update-Sites.log`.

## The CREATE Lockdown Kit

The [kit](kit) folder holds the scripts that set up each student PC. To use it:

1. Open [kit/CREATE Lockdown Kit.zip](kit/CREATE%20Lockdown%20Kit.zip) and click the download button (Download raw file).
2. Copy the zip to a USB and extract it there, keeping all the files together in one folder.
3. On the PC, sign in to the Admin account, right click the launcher you need and choose Run as administrator:
   * `2 Admin setup.cmd` for a PC being set up for the first time (after `1 CREATE setup.cmd` has been run while signed in to CREATE)
   * `3 Lockdown update only.cmd` to apply the latest kit to a PC that is already set up
   * `4 Undo lockdown.cmd` to remove the lockdown

`README CREATE Lockdown Kit.pdf` explains how everything works and lists known fixes. The loose files in the kit folder are the same files as the zip, so you can read them here.

When the kit changes, upload the new files here so every centre gets the same version.

## Before you add a site

* Open it on a staff PC first and check it is right for students.
* Avoid sites that host anything anyone uploads (for example all of github.io), since that includes unblocked games sites.
* Only the sites list updates from here. Bookmarks, start pages, programs and other settings still need the CREATE Lockdown Kit run from the USB.
