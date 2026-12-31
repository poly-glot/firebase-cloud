# Cloud dev box

A spot VM for day-to-day development, defined in `terraform/apps/devbox.tf`.

`devbox_zones` is empty, so no VM or disk exists. "Remove it and bring it back" below restores the box from its
kept snapshot. The commands in this file apply once it is back.

- **Machine:** `c3-standard-8` (8 vCPU, 32 GiB) in Milan, `europe-west8-b`. The
  spot price was $33.88 a month on 2026-12-13.
- **Disks:** a 30 GiB boot disk that can be thrown away, and a 100 GiB pd-ssd
  data disk mounted at `/home`. The data disk holds every project, every
  toolchain and Docker's storage.
- **Snapshots:** the data disk is snapshotted every 4 hours and each snapshot is
  kept for 3 days. Snapshots are stored in the `eu` multi-region, so they can be
  restored in any EU region.
- **Preemption:** when Google needs the capacity back, the VM stops and keeps
  its disks. It does not start again on its own.

## First start

The startup script installs everything on the first boot, which takes about 10
minutes. It installs:

- Docker, Chrome, Xfce, TigerVNC and noVNC
- Node 22, gh and tmux
- Deno 2.5.6, Claude Code, Rust, .NET (LTS), SDKMAN with Java 21 and Maven, and
  Zig 0.17.1
- kubectl 1.36.1, helm 4.3.3 and the OCI CLI 3.36.0

Add the three secret values once, from your own machine. Paste each value at the
prompt, then press Ctrl-D:

```sh
gcloud secrets versions add devbox-claude-token --data-file=-
gcloud secrets versions add devbox-github-token --data-file=-
gcloud secrets versions add devbox-vnc-password --data-file=-
```

- The Claude token comes from `claude setup-token`.
- The GitHub token is a fine-grained token with Contents, Pull requests and
  Workflows read and write, and Actions and Metadata read.
- The VNC password is cut to 8 characters by VNC itself.

The tokens are read into the shell at login and never written to disk.

## Claude sign-in and Chrome

Claude in Chrome needs a claude.ai sign-in; it refuses the long-lived
`devbox-claude-token`. Once `dev` has signed in with `/login` (stored in
`~/.claude/.credentials.json` on the data disk), login shells stop exporting
`CLAUDE_CODE_OAUTH_TOKEN`, so new sessions use the sign-in and can drive the
box's Chrome. The token stays as the fallback for a box that hasn't signed in.

## Oracle Cloud and Kubernetes

The box uses your OCI `DEFAULT` profile, so it has the same Oracle Cloud and
cluster rights as you. Two secrets hold it: `devbox-oci-api-key` (the private
key) and `devbox-oci-config` (that profile, with `key_file` set to
`/dev/shm/devbox-oci/oci_api_key.pem`). At login they are unpacked into
`/dev/shm/devbox-oci`, which lives in memory and is gone after a reboot, and
`OCI_CLI_CONFIG_FILE` points there.

Docker reads its config from `/dev/shm/devbox-docker`, unpacked at login from
`devbox-docker-config`. It holds the `lhr.ocir.io` login the cluster's
`ocirsecret` pull secret uses, so `docker pull lhr.ocir.io/lrhvckxzwf3l/...`
works. The cluster runs on arm64 nodes, so pull its images with
`--platform linux/arm64`.

kubectl reads `~/.kube/config`. Create it once on a new box, with the cluster's
id from `oci ce cluster list --compartment-id <tenancy-ocid>`:

```sh
oci ce cluster create-kubeconfig --cluster-id <cluster-ocid> --file ~/.kube/config \
  --region uk-london-1 --token-version 2.0.0 --kube-endpoint PUBLIC_ENDPOINT
```

## Connect

```sh
gcloud compute ssh devbox-europe-west8-b --zone europe-west8-b --tunnel-through-iap
sudo -iu dev
```

For the desktop, open the tunnel and leave it running:

```sh
gcloud compute start-iap-tunnel devbox-europe-west8-b 6080 --local-host-port=localhost:6080 --zone europe-west8-b
```

Then open <http://localhost:6080/vnc.html> in your browser.

Only Google's IAP range can reach ports 22 and 6080. All other inbound traffic
to the dev box is denied, including the default network's open SSH and RDP
rules.

## Start, stop and alerts

```sh
gcloud compute instances start devbox-europe-west8-b --zone europe-west8-b
gcloud compute instances stop devbox-europe-west8-b --zone europe-west8-b
```

You get an email when:

- the daily price check (07:00 UTC) finds the spot price more than 10% above
  the expected price, or the check itself fails;
- Google preempts the dev box.

## Move to another zone

Move when the dev box will not start because the zone has no spot capacity.
Try the other Milan zone, `europe-west8-c`, first. Next is Belgium,
`europe-west1-b`, where an `n4-standard-8` with a Hyperdisk Balanced disk cost
$37.84 a month on 2026-12-13. The Netherlands is a last resort, at $57.64 a
month.

1. Take a fresh snapshot of the data disk, so nothing since the last scheduled
   one is lost. This works while the VM is stopped:

   ```sh
   gcloud compute snapshots create devbox-move-$(date +%Y%m%d%H%M) \
     --source-disk devbox-data-europe-west8-b --source-disk-zone europe-west8-b \
     --storage-location eu
   ```

2. In `terraform/apps/devbox.tf`, add the new zone to `devbox_zones` with that
   snapshot's name, and open a pull request:

   ```hcl
   devbox_zones = {
     "europe-west8-b" = null
     "europe-west1-b" = "devbox-move-202612131200"
   }
   ```

   A region without an entry in `devbox_profiles` needs one first, with its
   machine type, disk type and the two spot SKU ids from the Cloud Billing
   Catalog.

3. Merge the pull request. The pipeline creates a new data disk from the
   snapshot and a new VM in that zone. The old disk is left as it was.

4. When the new box works, remove the old zone from `devbox_zones` in another
   pull request. Merging it deletes the old VM and its disk.

## Remove it and bring it back

A stopped VM still pays for its disks: 160 GiB of pd-ssd cost about £0.78 a day in December 2026. When the box is
not needed for a while, keep one snapshot and remove the rest.

1. Take the snapshot, and wait until it is `READY`. Do this before the merge in step 2, because merging deletes
   the data disk:

   ```sh
   gcloud compute snapshots create devbox-keep-$(date +%Y%m%d%H%M) \
     --source-disk devbox-data-europe-west8-b --source-disk-zone europe-west8-b \
     --storage-location eu
   gcloud compute snapshots list --filter="name~^devbox-keep" --format="table(name,status,diskSizeGb,storageBytes)"
   ```

2. Set `devbox_zones = {}` in a pull request and merge it. The pipeline deletes the VM, its boot disk, the data disk
   and the snapshot schedule. Anything only on the boot disk is lost. The secrets, service accounts and firewall
   rules stay.

3. To bring it back, set the zone to the snapshot's name in another pull request and merge it:

   ```hcl
   devbox_zones = {
     "europe-west8-b" = "devbox-keep-202612312359"
   }
   ```

Snapshots left by the schedule are no longer expired once the schedule is gone. Delete them by hand after the
`devbox-keep` snapshot is `READY`.

visual-claude cannot start a box while none exists. Terraform leaves `DEVBOX_INSTANCE` and `DEVBOX_ZONE` off its
service, and sets them again when the box returns.

## Operator account

`devbox-operator` is a service account for driving the dev box from a laptop
without your own gcloud login. On this VM only, it can get, start and stop the
VM, read its serial log, tunnel through IAP and log in with OS Login as an
admin. It has no other access. `terraform/apps/devbox-operator.tf` defines it,
and the `devbox` Claude agent on the Mac uses it from its own gcloud config
directory, `~/.config/gcloud-devbox`.
