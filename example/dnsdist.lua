local bpf = newBPFFilter({ ipv4MaxItems = 1024, ipv6MaxItems = 1024, qnamesMaxItems = 1024 })
setDefaultBPFFilter(bpf)
bpf:addRangeRule("192.0.2.0/24", 1)

local kvs = newLMDBKVStore("/var/lib/dnsdist/kvs.lmdb", "kvs")
print(kvs:lookup("example.com."))

-- The language server reports both calls below.
newCDBKVStore("/var/lib/dnsdist/kvs.cdb") -- missing-parameter
bpf:addRangeRule("192.0.2.0/24", "block") -- param-type-mismatch
