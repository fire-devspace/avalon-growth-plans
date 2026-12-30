# Avalon Vitality growth plans

The public site contains encrypted HTML generated with [StatiCrypt 3.5.4](https://github.com/robinmoisson/staticrypt) (MIT). It decrypts in the browser; there is no server-side access control. Keep the plaintext HTML and the password out of the repository and its history.

To rebuild or rotate the password, run `bash build.sh /absolute/private/path/to/plans.html` and enter the desired password at the hidden prompt. This requires Node.js and npm. It replaces `index.html` with the encrypted output. Before publishing, verify the login and all three plans. Password rotation only changes the current page, not copies or versions already published.
