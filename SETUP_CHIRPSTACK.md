#

<!-- TODO: do round 2 with screenshots... -->

1. Start up the chirpstack container stack with `docker-compose up` in `/chirpstack-docker`
2. Start up `lwnsimulator` with `./bin/lwnsimulator` in `/LWN-Simulator`. Configure the port in `config.json` e.g `7892`
3. Open LWN Simulator UI at configured port e.g `localhost:7892`
   1. Under `Components > Gateway Bridge`:
      1. set _Gateway Bridge's address_ to `localhost` and set _Gateway Bridge's Port_ to `1700` then save.
      2. Under `Components > Gateways > Add new gateway`, add a new _Virtual Gateway_, select _Active_.
      3. Name the gateway e.g `testGateway1`
      4. Generate a new MAC Address for the gateway
      5. (Optional) Set _KeepAlive_ to `30`seconds
      6. Save
   2. Check new gateway under `Components > Gateways > List Gateways`
   3. Under `Components > Devices > Add new device`:
      1. Under `Device's Settings > General`:
         1. Select _Active_ ✅
         2. Provide a _Name_ for the device e.g `device001`
         3. Generate a _DevEUI_
         4. Select a _Region_
      2. Under `Devices > Activation Settings`:
         1. Select _Otaa supported_ ✅
         2. Generate a new _App Key_
      3. Under `Devices > Frame Settings:
         1. Under `Uplink`:
            1. Set _Data Rate_ to `1`
            2. Set _FPort_ to `1`
            3. Set _Retransmission_ to `1`
            4. Set _FCnt_ to `1`
         2. Under `Downlink`:
            1. Select _(FCntDown) Disable frame-counter validation_ ✅
         3. Under `Payload`:
            1. Set _Uplink Interval_ to `60` seconds
            2. Provide a sample _Payload Hex String_ e.g `48656c6c6f20576f726c6421` (which is `Hello World!` in ASCII) or something else... TODO: test with different payloads/Base64 encoding??
         4. Save.
4. Open ChirpStack UI probably at `localhost:8080`
   1. Under `Network Server > Tenants > Add Tenant`:
      1. Provide a _Name_ e.g `testTenant1`
      2. (Optional) Provide a _Description_
      3. Select _Tenants can have gateways_ ✅
      4. Submit
   2. Under `Network Server > Tenant > Device Profiles > Add Device Profile`:
      1. Provide a _Name_ e.g `testDeviceProfile1`
      2. Select a _Region_ the same as the one selected in LWN Simulator
      3. (Optional) Provide a _Description_
      4. (Optional) Keep MAC version as default
      5. Submit
   3. Check the new device profile under `Network Server > Tenant > Device Profiles`
   4. Under
