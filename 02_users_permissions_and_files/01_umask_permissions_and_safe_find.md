# 02.1 · `umask` Permission Math & Space-Safe Batching ([`acl_umask_lab.sh`](acl_umask_lab.sh))

## What They Mean & Why We Need Them
Every new file starts with maximum base bits (`666` for files, `777` for directories), and Linux masks off (`& ~umask`) your **`umask`** bits automatically. Setting `umask 027` prevents newly written logs or keys from ever being world-readable by default!

---

## 1. Visual `umask 027` Bit Masking

```text
New Directory:  777 (rwxrwxrwx)  AND NOT  027 (----w-rwx)  =  750 (rwxr-x---)
New Regular File: 666 (rw-rw-rw-)  AND NOT  027 (----w-rwx)  =  640 (rw-r-----)
```

| `umask` | New File Mode | New Dir Mode | Security Posture |
|---|---|---|---|
| `022` | `644` (`rw-r--r--`) | `755` (`rwxr-xr-x`) | Standard desktop default (world-readable) |
| **`027`** | **`640` (`rw-r-----`)** | **`750` (`rwxr-x---`)** | **Server best practice** (group reads only; others blocked) |
| `077` | `600` (`rw-------`) | `700` (`rwx------`) | Private SSH keys, `.env` secrets |
