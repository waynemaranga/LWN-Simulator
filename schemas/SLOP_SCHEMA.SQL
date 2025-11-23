-- Slop straight from Sonnet 4.5; don't use (yet)
-- Tenant/Organization table
CREATE TABLE tenants (
    tenant_id UUID PRIMARY KEY,
    tenant_name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Application table
CREATE TABLE applications (
    application_id UUID PRIMARY KEY,
    tenant_id UUID NOT NULL REFERENCES tenants(tenant_id) ON DELETE CASCADE,
    application_name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(tenant_id, application_name)
);

-- Device profile table
CREATE TABLE device_profiles (
    device_profile_id UUID PRIMARY KEY,
    device_profile_name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Devices table
CREATE TABLE devices (
    dev_eui VARCHAR(16) PRIMARY KEY,
    tenant_id UUID NOT NULL REFERENCES tenants(tenant_id) ON DELETE CASCADE,
    application_id UUID NOT NULL REFERENCES applications(application_id) ON DELETE CASCADE,
    device_profile_id UUID NOT NULL REFERENCES device_profiles(device_profile_id) ON DELETE RESTRICT,
    device_name VARCHAR(255) NOT NULL,
    device_class_enabled VARCHAR(20) NOT NULL,
    dev_addr VARCHAR(8),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Device tags (key-value pairs)
CREATE TABLE device_tags (
    dev_eui VARCHAR(16) REFERENCES devices(dev_eui) ON DELETE CASCADE,
    tag_key VARCHAR(255) NOT NULL,
    tag_value TEXT,
    PRIMARY KEY (dev_eui, tag_key)
);

-- Gateways table
CREATE TABLE gateways (
    gateway_id VARCHAR(16) PRIMARY KEY,
    gateway_name VARCHAR(255),
    location_latitude DOUBLE PRECISION,
    location_longitude DOUBLE PRECISION,
    location_altitude DOUBLE PRECISION,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Main uplink messages table
CREATE TABLE uplink_messages (
    id BIGSERIAL PRIMARY KEY,
    deduplication_id UUID UNIQUE NOT NULL,
    dev_eui VARCHAR(16) NOT NULL REFERENCES devices(dev_eui) ON DELETE CASCADE,
    time TIMESTAMP WITH TIME ZONE NOT NULL,
    dev_addr VARCHAR(8) NOT NULL,
    adr BOOLEAN NOT NULL,
    dr INTEGER NOT NULL,
    f_cnt INTEGER NOT NULL,
    f_port INTEGER,
    confirmed BOOLEAN NOT NULL,
    data TEXT, -- Base64 encoded payload
    decoded_data JSONB, -- For storing decoded payload
    region_config_id VARCHAR(50),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    -- Indexes for common queries
    INDEX idx_uplink_dev_eui (dev_eui),
    INDEX idx_uplink_time (time DESC),
    INDEX idx_uplink_dedup (deduplication_id),
    INDEX idx_uplink_fcnt (dev_eui, f_cnt)
);

-- TX Info (transmission parameters)
CREATE TABLE uplink_tx_info (
    uplink_id BIGINT PRIMARY KEY REFERENCES uplink_messages(id) ON DELETE CASCADE,
    frequency BIGINT NOT NULL,
    bandwidth INTEGER,
    spreading_factor INTEGER,
    code_rate VARCHAR(20)
);

-- RX Info (reception information from gateways)
CREATE TABLE uplink_rx_info (
    id BIGSERIAL PRIMARY KEY,
    uplink_id BIGINT NOT NULL REFERENCES uplink_messages(id) ON DELETE CASCADE,
    gateway_id VARCHAR(16) NOT NULL REFERENCES gateways(gateway_id) ON DELETE CASCADE,
    uplink_id_gw INTEGER, -- Gateway's internal uplink ID
    gw_time TIMESTAMP WITH TIME ZONE,
    ns_time TIMESTAMP WITH TIME ZONE,
    time_since_gps_epoch INTERVAL,
    rssi INTEGER NOT NULL,
    snr DOUBLE PRECISION NOT NULL,
    channel INTEGER,
    context TEXT,
    crc_status VARCHAR(20),
    location_latitude DOUBLE PRECISION,
    location_longitude DOUBLE PRECISION,
    location_altitude DOUBLE PRECISION,
    
    INDEX idx_rx_uplink (uplink_id),
    INDEX idx_rx_gateway (gateway_id),
    INDEX idx_rx_rssi (rssi),
    INDEX idx_rx_snr (snr)
);

-- Create indexes for better query performance
CREATE INDEX idx_devices_tenant ON devices(tenant_id);
CREATE INDEX idx_devices_application ON devices(application_id);
CREATE INDEX idx_applications_tenant ON applications(tenant_id);

-- Create a view for easy querying of complete uplink data
CREATE VIEW uplink_messages_full AS
SELECT 
    um.*,
    d.device_name,
    d.device_class_enabled,
    t.tenant_name,
    a.application_name,
    dp.device_profile_name,
    uti.frequency,
    uti.bandwidth,
    uti.spreading_factor,
    uti.code_rate
FROM uplink_messages um
JOIN devices d ON um.dev_eui = d.dev_eui
JOIN tenants t ON d.tenant_id = t.tenant_id
JOIN applications a ON d.application_id = a.application_id
JOIN device_profiles dp ON d.device_profile_id = dp.device_profile_id
LEFT JOIN uplink_tx_info uti ON um.id = uti.uplink_id;

-- Function to update the updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply the trigger to relevant tables
CREATE TRIGGER update_tenants_updated_at BEFORE UPDATE ON tenants
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    
CREATE TRIGGER update_applications_updated_at BEFORE UPDATE ON applications
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    
CREATE TRIGGER update_device_profiles_updated_at BEFORE UPDATE ON device_profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    
CREATE TRIGGER update_devices_updated_at BEFORE UPDATE ON devices
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();