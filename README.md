# Java 25 image with Oracle GraalVM

Drop-in replacement for `ghcr.io/pelican-eggs/yolks:java_25`. It has the same user, entrypoint, Java path and packages.
Tested with GraalVM 25.6.5.1 (Java 25.0.5.1) and Paper 26.4.1.

## Publish

Push this folder to a GitHub repository (branch `main`). The workflow builds for amd64 and arm64 and pushes
`ghcr.io/<owner>/yolks:java_25_graalvm`. It runs again each Monday and gets the newest GraalVM 25 release.
After the first run, set the package to **Public** on GitHub (Packages > yolks > Package settings), or Wings cannot pull it.

## Use in Pelican

Admin > Eggs > your Minecraft egg > Docker Images: add a name (`Java 25 GraalVM`) and the image address.
Then select it on the server's Startup page and restart the server.

## Notes

- Java 25 only. Software that needs Java 21 or older must keep its old image.
- Oracle GraalVM is under the GraalVM Free Terms and Conditions (LICENSE.txt in the JDK). You must not charge for the image.
- Pin a release line: `docker build --build-arg GRAAL_LINE=25i6 .`
