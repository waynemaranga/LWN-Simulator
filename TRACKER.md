# TRACKER FOR SHXT. USE `git blame`

- Use `git blame`
- `make build` didn't work because no `statik` in `$PATH`
- Manually installed `statik` in `$GOPATH` and `sudo ln -sv ~/go/bin/statik /usr/local/bin/` to get `statik`
- TODO: see how to access metrics; check port in `config.json`
- Installing InfluxDB: `https://docs.influxdata.com/influxdb3/core/install/#install`; manually extracted to `~/Public/` and symlinked to `/usr/local/bin/`, didn't work in `/opt/` for some reason (permissions?)
- Devices & gateways seem to persist in LWN Simulator; TODO: check where stored (probably in cache? share?)
