const std = @import("std");
const input = @embedFile("input.txt");

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;

    var list: std.ArrayList(u32) = .empty;
    defer list.deinit(gpa);

    var it = std.mem.tokenizeScalar(u8, input, '\n');

    while (it.next()) |num| {
        const n = try std.fmt.parseInt(u32, num, 10);
        try list.append(gpa, n);
    }


    std.mem.sortUnstable(u32, list.items, {}, std.sort.asc(u32));

    const max_num = list.items[list.items.len - 1];
    var count_list = try gpa.alloc(u32, max_num + 1);
    defer gpa.free(count_list);

    @memset(count_list[0..], 0);
    
    for (list.items) |val| {
        // std.debug.print("{d}\n\n", .{val});
        count_list[val] += 1;
    } 

    std.mem.replaceScalar(u32, count_list, 0, std.math.maxInt(u32));
    std.log.info("{any}", .{count_list});

    var res: usize = 1;
    var i: u32 = 0;
    while(i < 3):(i+=1){
        const min_idx = std.sort.argMin(u32, count_list, {}, std.sort.asc(u32));
        std.debug.print("{d}\n", .{min_idx.?});
        res *= min_idx.?;
        count_list[min_idx.?] = std.math.maxInt(u32);
    }

    std.debug.print("answer to part-1 is {d}", .{res});

}
