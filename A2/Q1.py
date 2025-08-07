from scapy.all import * 

def handle_icmp(pkt): 
	# TODO: Check if the packet is an ICMP Echo Request (type 8) 
	# TODO: Craft an ICMP Echo Reply with correct fields 
	# TODO: Send the reply using send() or sendp() 
	pass 

# Listen for ICMP packets and call handle\_icmp on each one 
sniff(filter="icmp", prn=handle_icmp)