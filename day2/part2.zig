const std = @import("std");
const input = @embedFile("input.txt");
const InputType = @TypeOf(input);
const SinglylinkedList = std.SinglyLinkedList;
const HashMap = std.AutoHashMap(u8, u32);

const colors: [6]u8 = .{'r', 'o', 'y', 'g', 'b', 'v'};

const L = struct {
    data: u8, 
    node: SinglylinkedList.Node = .{},
};

fn buildLinkedList(list: *SinglylinkedList, nodes: []L) void {

    for (colors[0..], 0..) |val, i| {
        nodes[i] = .{ .data = val };

    }

    list.prepend(&nodes[0].node); //red is the first node
    for (nodes[0..nodes.len-1], 0..) |*node, i| {
        node.node.insertAfter(&nodes[i+1].node);
    }

    // last one links to the first making the list circular
    nodes[nodes.len-1].node.next = &nodes[0].node; 

}

fn findDistance(list: *SinglylinkedList, command_input: []const u8) u32 {

    var node_ptr: *SinglylinkedList.Node = list.first.?;
    var distance: u32 = 0;
    for (command_input) |command| {
        std.debug.print("Command: {c}\n", .{command});
        while (true) {
            node_ptr = node_ptr.next.?;
            distance += 1;
            const node_parent_ptr: *L = @fieldParentPtr("node", node_ptr);
            std.debug.print("> Node {c} at a distance of {d}\n", 
            .{node_parent_ptr.data, distance});

            if (node_parent_ptr.data == command) break;
        }


    }

    return distance;
}

fn fillBuckets(map: *HashMap, buckets: []const u8, items: [] const u8) !void {

    // initialize the buckets with 0 counts of items
    for (buckets) |key| {
        try map.put(key, 0);
    }

    // fill the buckets with their items
    for (items) |key| {
        const current_count = map.get(key).?;
        try map.put(key, current_count + 1);
    }

}

fn bestNextAvailableColor(map: *HashMap, command: u8) ?u8 {

    for (0..6) |i| {
        const key_idx = std.mem.findScalar(u8, colors[0..], command).?;
        const farthest_idx = ( key_idx + colors.len - i ) % colors.len;
        const farthest_color =  colors[farthest_idx];
        std.debug.print("furthest: {c}\n", .{farthest_color});
        const items_left = map.get(farthest_color).?;
        if (items_left == 0) continue else return farthest_color;
    }

    return null;
}

fn maxDistanceCommand(map: *HashMap, command_input: []const u8, output_str: []u8) !void {

    // initial prompt to build the output command string 
    // robot starts at red
    var prompt: u8 = 'r';
    var j: u32 = 0;

    while (j < command_input.len) {
        defer j += 1;
        // try each color from max to min distance relative to command , given the color
        // is available in the bucket
        prompt = bestNextAvailableColor(map, prompt).?;
        output_str[j] = prompt;

        try map.put(prompt, map.get(prompt).? - 1);

    }
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();

    // make a hashmap with colors as key and their occurance count as value
    var map = HashMap.init(allocator);
    try fillBuckets(&map, colors[0..], input[0..input.len - 1]);
    var it = map.keyIterator();
    while (it.next()) |key| {
        const val = map.get(key.*).?;
        std.debug.print("{c} : {d}\n", .{key.*, val});

    }

    
    std.debug.print("{any}\n\n", .{input});
    const result_commands = try allocator.alloc(u8, input.len - 1);
    try maxDistanceCommand(&map, input[0..input.len - 1], result_commands);

    std.debug.print("{s}", .{result_commands});

    var list: SinglylinkedList = .{};
    var nodes: [colors.len]L = undefined;
    buildLinkedList(&list, &nodes);
    const distance = findDistance(&list, result_commands);
    std.debug.print("THE DISTANCE IS {d}\n", .{distance});

}

