--- @meta

--- These are all the functions, objects and methods related to the :doc:`dnsdist:advanced/ebpf`.
---
--- !doctype module
--- @class ebpf
local ebpf = {}

--- This is the eBPF equivalent of :func:`addDynBlocks`, blocking a set of addresses for (optionally) a number of seconds, using an eBPF dynamic filter.
--- The default number of seconds to block for is 10.
--- Since 1.6.0, the use of a :ref:`DynBlockRulesGroup` is a much more efficient way of doing the same thing.
---
--- @param addresses table set of Addresses as returned by an :ref:`exceed function <exceedfuncs>`
--- @param dynbpf DynBPFFilter The dynamic eBPF filter to use
--- @param seconds? integer The number of seconds this block to expire
--- @param msg? string A message to display while inserting the block
function addBPFFilterDynBlocks(addresses, dynbpf, seconds, msg) end

--- Return a new eBPF socket filter with a maximum of maxV4 IPv4, maxV6 IPv6 and maxQNames qname entries in the block tables.
--- Maps can be pinned to a filesystem path, which makes their content persistent across restarts and allows external programs to read their content and to add new entries. dnsdist will try to load maps that are pinned to a filesystem path on startups, inheriting any existing entries, and fall back to creating them if they do not exist yet. Note that the user dnsdist is running under must have the right privileges to read and write to the given file, and to go through all the directories in the path leading to that file. The pinned path must be on a filesystem of type ``BPF``, usually below ``/sys/fs/bpf/``.
---
--- !doc signature:
--- !doc signature: (v4Parameters: table, v6Parameters: table, qnamesParameters: table): BPFFilter --(1.7.x)
--- !doc signature: (maxV4: integer, maxV6: integer, maxQNames: integer): BPFFilter --(before 1.7.0)
--- @param options BPFFilterOptions A table with key: value pairs with options.
--- @return BPFFilter
function newBPFFilter(options) end

--- Options for :func:`newBPFFilter`.
---
--- @class BPFFilterOptions
--- @field ipv4MaxItems? integer The maximum number of entries in the IPv4 map. Default is 0 which will not allow any entry at all.
--- @field ipv4PinnedPath? string The filesystem path this map should be pinned to.
--- @field ipv6MaxItems? integer The maximum number of entries in the IPv6 map. Default is 0 which will not allow any entry at all.
--- @field ipv6PinnedPath? string The filesystem path this map should be pinned to.
--- @field cidr4MaxItems? integer The maximum number of entries in the IPv4 range block map. Default is 0 which will not allow any entry at all.
--- @field cidr4PinnedPath? string The filesystem path this map should be pinned to.
--- @field cidr6MaxItems? integer The maximum number of entries in the IPv6 range block map. Default is 0 which will not allow any entry at all.
--- @field cidr6PinnedPath? string The filesystem path this map should be pinned to.
--- @field qnamesMaxItems? integer The maximum number of entries in the qname map. Default is 0 which will not allow any entry at all.
--- @field qnamesPinnedPath? string The filesystem path this map should be pinned to.
--- @field external? boolean If set to true, DNSDist does not load the internal eBPF program.

--- Return a new dynamic eBPF filter associated to a given BPF Filter.
---
--- @param bpf BPFFilter The underlying eBPF filter
--- @return DynBPFFilter
function newDynBPFFilter(bpf) end

--- When used at configuration time, the corresponding BPFFilter will be attached to every bind.
---
--- @param filter BPFFilter The filter to attach
function setDefaultBPFFilter(filter) end

--- Register a DynBPFFilter filter so that it appears in the web interface and the API.
---
--- @param dynbpf DynBPFFilter The dynamic eBPF filter to register
function registerDynBPFFilter(dynbpf) end

--- Remove a DynBPFFilter filter from the web interface and the API.
---
--- @param dynbpf DynBPFFilter The dynamic eBPF filter to unregister
function unregisterDynBPFFilter(dynbpf) end

--- Represents an eBPF filter
---
--- @class BPFFilter
local BPFFilter = {}

--- Attach this filter to every bind already defined.
--- This is the run-time equivalent of :func:`setDefaultBPFFilter`.
--- This method can be used at run-time only.
function BPFFilter:attachToAllBinds() end

--- Block this address
---
--- @param address ComboAddress The address to block
function BPFFilter:block(address) end

--- Block all IP addresses in this range.
---
--- DNSDist eBPF code first checks if an exact IP match is found, then if a range matches, and finally if a DNSName does.
---
--- @param netmask string The ip range to block, allow or truncate
--- @param action integer set ``action``  to ``0`` to allow a range, set ``action`` to ``1`` to block a range, set ``action`` to ``2`` to truncate a range.
--- @param force? boolean When ``force`` is set to true, DNSDist always accepts adding a new item to BPF maps, even if the item to be added may already be included in the larger network range. Default is false.
function BPFFilter:addRangeRule(netmask, action, force) end

--- .. versionchanged:: 2.0.0
---
---    Before 2.0.0 the value used to block queries for all types was 255. It also used to be the default value. This was changed because it prevented blocking only queries for the ``ANY`` (255) qtype.
---
--- Block queries for this exact qname. An optional qtype can be used, defaults to 65535 which blocks queries for all types.
---
--- @param name DNSName The name to block
--- @param qtype? integer QType to block
function BPFFilter:blockQName(name, qtype) end

--- Print the block tables.
function BPFFilter:getStats() end

--- Unblock this address.
---
--- @param address ComboAddress The address to unblock
function BPFFilter:unblock(address) end

--- @param netmask string The rule you want to remove
function BPFFilter:rmRangeRule(netmask) end

--- List all range rule.
function BPFFilter:lsRangeRule() end

--- .. versionchanged:: 2.0.0
---
---    Before 2.0.0 the value used to block queries for all types was 255. It also used to be the default value. This was changed because it prevented blocking only queries for the ``ANY`` (255) qtype.
---
--- Remove this qname from the block list.
---
--- @param name DNSName the name to unblock
--- @param qtype? integer The qtype to unblock
function BPFFilter:unblockQName(name, qtype) end

--- Represents a dynamic eBPF filter, allowing the use of ephemeral rules to an existing eBPF filter. Note that since 1.6.0 the default BPF filter set via :func:`setDefaultBPFFilter` will automatically be used by a :ref:`DynBlockRulesGroup`, becoming the preferred way of dealing with ephemeral rules.
---
--- @class DynBPFFilter
local DynBPFFilter = {}

--- Remove the expired ephemeral rules associated with this filter.
function DynBPFFilter:purgeExpired() end

--- Exclude this range, or list of ranges, meaning that no dynamic block will ever be inserted for clients in that range. Default to empty, meaning rules are applied to all ranges. When used in combination with :meth:`DynBPFFilter.includeRange`, the more specific entry wins.
---
--- @param netmasks string|string[] A netmask, or list of netmasks, as strings, like for example "192.0.2.1/24"
function DynBPFFilter:excludeRange(netmasks) end

--- Include this range, or list of ranges, meaning that rules will be applied to this range. When used in combination with :meth:`DynBPFFilter.excludeRange`, the more specific entry wins.
---
--- @param netmasks string|string[] A netmask, or list of netmasks, as strings, like for example "192.0.2.1/24"
function DynBPFFilter:includeRange(netmasks) end
