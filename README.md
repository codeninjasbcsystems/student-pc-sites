# Code Ninjas BC student PCs

This page holds the list of websites students can open, and the kit that sets up each student PC.

## Quick guide for staff

**Start here. You don't need anything else on this page for day to day work.**

### The two logins on every student PC

| Login | Who uses it | What it can do |
|---|---|---|
| **CREATE** | Students, every class | Chrome (approved sites only), Unity, Godot, Task Manager |
| **Admin** | Staff only | Everything |

* Never tell a student the Admin password, and never sign a student in to Admin.
* If a student needs something CREATE can't do, ask a manager. Don't let them use Admin as a workaround.

### Common situations

**A website a class needs is blocked**
Post the full address in Discord and tag your manager. Once it's added, every PC picks it up by itself within about 20 minutes.

**Something won't open or keeps crashing**
1. Close the program and try again.
2. Sign out of CREATE and sign back in.
3. Restart the PC.
4. Still broken? Take a photo of the error, note the PC's name or number, and post both in Discord.

**A Unity project takes a long time to open**
That's normal the first time a project opens on a PC. The second time is fast. On a newly set up PC, open each student's project once before class.

**Something needs changing in Windows Settings for CREATE** (for example the default browser or the mouse speed)
CREATE can't open Settings. Ask a manager to undo the lockdown, change the setting in CREATE, then turn the lockdown back on (steps below).

**A manager asks you to update a PC**
1. Download the kit and put it on a USB (see "The CREATE Lockdown Kit" below).
2. On the student PC, sign in to **Admin**.
3. On the USB, right click **3 Lockdown update only.cmd** and choose **Run as administrator**. Click Yes if Windows asks.
4. Wait for the green **DONE** line, then close the window.
5. Restart the PC.

**Undo the lockdown and turn it back on** (managers)
1. Sign in to **Admin**, right click **4 Undo lockdown.cmd** on the USB, and choose **Run as administrator**.
2. Sign in to **CREATE** and make the change.
3. Sign back in to **Admin** and run **3 Lockdown update only.cmd** the same way.

**You need the curriculum drive**
1. Open File Explorer, type the drive's address in the address bar and press Enter. The address and login are in the Google Sheet on the CD computer.
2. On a student login (CREATE), **don't** tick "Remember my credentials", so students can't open it later.
3. When you're done, sign out of CREATE (or restart the PC) to close it.

### Setting up a new PC

Passwords are in the Google Sheet on the CD computer. Don't write them anywhere else.

1. **Make the CREATE login.** Signed in to Admin, open Settings, Accounts, Other users, and add a local account called **CREATE** with the student password. Leave it as a Standard user.
2. **Get the kit.** Download `kit/CREATE Lockdown Kit.zip` from this page, right click it, choose **Extract All**, and extract it to `C:\Users\Public\Documents`, so both logins can reach it.
3. **Sign in to CREATE** and double click **1 CREATE setup.cmd**. When Default apps opens, click **Google Chrome** and then **Set default**. This step matters: without it, Unity's Google sign in won't work. Sign out.
4. **Sign in to Admin**, right click **2 Admin setup.cmd**, choose **Run as administrator**, click Yes, and wait for the green **DONE** line. If Unity Hub or Godot is missing, it downloads and installs them first, so leave the window open. Restart the PC.
5. **Sign in to CREATE** and check it: Chrome opens EdClub and Ninja Hub, and other sites are blocked.
6. **Sign in to the shared Google account** on the Google website in Chrome, then sign in to Unity Hub with Google. Click **Open** when Chrome asks to open Unity Hub.
7. **If Unity Hub shows no editor**, sign in to Admin, open Unity Hub, go to Installs, Install Editor, and install **2022.3.62f3**. Then run **3 Lockdown update only.cmd** as administrator so the new editor is allowed through the firewall.
8. **Open each student's Unity project once.** The first open on a new PC is slow; after that it's fast.

### Please don't

* Edit any of the files in the kit folder.
* Try to get around a blocked site or program. Ask instead, so it gets fixed for every centre.

## For managers and technical staff

`allowed-sites.txt` is the list of websites the CREATE account can open in Chrome on every Code Ninjas BC student PC. Everything below explains how to change it and how the kit works.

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
