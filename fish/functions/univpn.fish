function univpn
    # Split tunnel via vpn-slice: only these routes/hosts go through the VPN.
    # HOST:IP entries are added to /etc/hosts for the lifetime of the session.
    set -l routes \
        10.102.0.181/32 \
        162.159.128.0/20 \
        66.22.0.0/16 \
        10.111.2.91 \
        10.111.1.34 \
        100.89.112.113

    sudo openconnect \
        --user=enesemre.aydogan21@ogr.atauni.edu.tr \
        --protocol=gp \
        --csd-wrapper=/usr/lib/openconnect/hipreport.sh \
        --disable-ipv6 \
        --script "vpn-slice $routes" \
        sslportal.atauni.edu.tr
end
