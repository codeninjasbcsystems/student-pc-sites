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

## Before you add a site

* Open it on a staff PC first and check it is right for students.
* Avoid sites that host anything anyone uploads (for example all of github.io), since that includes unblocked games sites.
* Only the sites list updates from here. Bookmarks, start pages, programs and other settings still need the CREATE Lockdown Kit run from the USB.
