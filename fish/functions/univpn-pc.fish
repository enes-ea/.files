function univpn-pc
    sudo openconnect \
        --user=enesemre.aydogan21@ogr.atauni.edu.tr \
        --protocol=gp \
        --csd-wrapper=/usr/lib/openconnect/hipreport.sh \
        --script "vpn-slice 10.102.0.181/32 162.159.128.0/20 66.22.0.0/16" \
        sslportal.atauni.edu.tr
end
