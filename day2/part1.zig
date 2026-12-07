const std = @import("std");
const input = @embedFile("input.txt");
const SinglylinkedList = std.SinglyLinkedList;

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


pub fn main() !void {
    var list: SinglylinkedList = .{};
    var nodes: [colors.len]L = undefined;
    buildLinkedList(&list, &nodes);

    var node_ptr: *SinglylinkedList.Node = list.first.?;
    var distance: u32 = 0;
    for (input[0..input.len-1]) |command| {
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
}


