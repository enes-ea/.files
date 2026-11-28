function univpn
    sudo openconnect \
        --user=enesemre.aydogan21@ogr.atauni.edu.tr \
        --protocol=gp \
        --csd-wrapper=/usr/lib/openconnect/hipreport.sh \
        --script "vpn-slice 172.17.12.30/32 172.17.12.31/32 172.17.12.32/32 172.17.12.33/32 10.102.0.181/32 162.159.128.0/20 66.22.0.0/16" \
        sslportal.atauni.edu.tr
end
