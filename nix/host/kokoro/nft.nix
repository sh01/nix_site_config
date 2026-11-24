{wgInPortStr,...}: ''
flush ruleset;

table inet filter0 {
	chain a_input {
		type filter hook input priority 0; policy accept;
		iif "lo" counter accept
    iif "eth_lan" counter goto ext_in
    iifname "c_wg0" counter goto wg0_in
	}

	chain a_output {
		type filter hook output priority 0; policy accept;
	}

  chain l_forward {
    type filter hook forward priority filter; policy drop;
    iifname "ve-browsers" counter accept
    oifname "ve-browsers" counter goto notnew
    iif "c_wg0" counter goto notnew
  }
  chain wg0_in {
    ip version 4 counter goto block
    # Prometheus exporters
    #ip6 saddr fd9d:1852:3555:101:0000::1 tcp dport 9100-9101 counter accept
    ip6 nexthdr ipv6-icmp icmpv6 type { nd-neighbor-solicit, packet-too-big, nd-neighbor-advert, destination-unreachable, nd-router-advert, time-exceeded, echo-request} counter accept
    ip6 saddr fd9d:1852:3555:101::b tcp dport {${wgInPortStr}} counter accept
    counter goto notnew
  }

	chain ext_in {
		ip protocol icmp icmp type { echo-request, destination-unreachable, time-exceeded, parameter-problem} counter accept
		ip6 nexthdr ipv6-icmp icmpv6 type { nd-neighbor-solicit, packet-too-big, nd-neighbor-advert, destination-unreachable, nd-router-advert, time-exceeded, echo-request} counter accept
    udp dport {57235} counter accept
		counter goto notnew
	}

	chain notnew {
		ct state { established, related} accept
		goto block
	}

	chain block {
		meta l4proto tcp counter reject with tcp reset
		counter reject
		counter drop
	}
}

table inet nat {
  chain postrouting {
    type nat hook postrouting priority filter; policy accept;
    oifname "eth_lan" masquerade
  }
}
''
