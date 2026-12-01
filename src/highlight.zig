const std = @import("std");
const Region = @import("region.zig").Region;

// A source line with an exclusive end at its newline or the end of input.
const LineInfo = struct {
    start: usize,
    end: usize,
    line_number: usize,
};

pub const HighlightConfig = struct {
    context_lines: usize = 2,
    underline_char: u8 = '^',
    show_line_numbers: bool = true,
};

fn parseLines(source: []const u8, allocator: std.mem.Allocator) !std.ArrayListUnmanaged(LineInfo) {
    var lines = std.ArrayListUnmanaged(LineInfo).empty;

    if (source.len == 0) {
        return lines;
    }

    var line_start: usize = 0;
    var line_number: usize = 1;

    for (source, 0..) |char, i| {
        if (char == '\n') {
            try lines.append(allocator, LineInfo{
                .start = line_start,
                .end = i,
                .line_number = line_number,
            });
            line_start = i + 1;
            line_number += 1;
        }
    }

    if (line_start <= source.len) {
        try lines.append(allocator, LineInfo{
            .start = line_start,
            .end = source.len,
            .line_number = line_number,
        });
    }

    return lines;
}

const AffectedLines = struct {
    start_line: ?usize,
    end_line: ?usize,
};

/// Find the lines containing a region's start and end positions.
fn findAffectedLines(lines: []const LineInfo, region: Region) AffectedLines {
    var start_line: ?usize = null;
    var end_line: ?usize = null;

    for (lines, 0..) |line, i| {
        if (start_line == null and region.start >= line.start and region.start <= line.end) {
            start_line = i;
        }

        if (region.end >= line.start and region.end <= line.end) {
            end_line = i;
        }
    }

    return .{ .start_line = start_line, .end_line = end_line };
}

/// Find the line containing a specific position (for zero-length regions)
fn findPositionLine(lines: []const LineInfo, position: usize) AffectedLines {
    for (lines, 0..) |line, i| {
        if (position >= line.start and position <= line.end) {
            return .{ .start_line = i, .end_line = i };
        }
    }
    return .{ .start_line = null, .end_line = null };
}

fn calculateDisplayRange(affected_start: usize, affected_end: usize, total_lines: usize, context: usize) struct {
    start: usize,
    end: usize,
} {
    const start = if (affected_start >= context) affected_start - context else 0;
    const end = @min(affected_end + context + 1, total_lines);
    return .{ .start = start, .end = end };
}

fn calculateLineNumberWidth(max_line_number: usize) usize {
    if (max_line_number == 0) return 1;
    var width: usize = 0;
    var num = max_line_number;
    while (num > 0) {
        width += 1;
        num /= 10;
    }
    return width;
}

/// Generate underline for a region within a line
fn writeUnderline(
    writer: anytype,
    line: LineInfo,
    region: Region,
    source: []const u8,
    line_number_width: usize,
    show_line_numbers: bool,
    underline_char: u8,
) !void {
    const region_start = @max(region.start, line.start);
    const region_end = @min(region.end, line.end);

    if (region_start >= region_end) return;

    if (show_line_numbers) {
        var padding = line_number_width;
        while (padding > 0) {
            try writer.print(" ", .{});
            padding -= 1;
        }
        try writer.print(" ▏ ", .{});
    }

    const line_content = source[line.start..line.end];
    var first_non_whitespace: ?usize = null;
    for (line_content, 0..) |char, i| {
        if (char != ' ' and char != '\t') {
            first_non_whitespace = i;
            break;
        }
    }

    const underline_start = region_start - line.start;
    const underline_end = region_end - line.start;

    // Leave leading indentation unmarked when the region includes the text.
    var skip_leading_whitespace = false;
    if (first_non_whitespace) |first_non_ws| {
        if (underline_start <= first_non_ws and underline_end > first_non_ws) {
            skip_leading_whitespace = true;
        }
    }

    for (line_content, 0..) |char, i| {
        const abs_pos = line.start + i;
        if (abs_pos >= region_start) break;

        if (char == '\t') {
            try writer.print("\t", .{});
        } else {
            try writer.print(" ", .{});
        }
    }

    for (line_content[underline_start..underline_end], underline_start..) |char, i| {
        if (skip_leading_whitespace and first_non_whitespace != null and i < first_non_whitespace.?) {
            if (char == '\t') {
                try writer.print("\t", .{});
            } else {
                try writer.print(" ", .{});
            }
        } else {
            if (char == '\t') {
                try writer.print("\t", .{});
            } else {
                try writer.print("{c}", .{underline_char});
            }
        }
    }

    try writer.print("\n", .{});
}

/// Highlight the position just past the input, including context lines.
pub fn highlightEndPosition(source: []const u8, writer: anytype, config: HighlightConfig) !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var lines = try parseLines(source, allocator);
    defer lines.deinit(allocator);

    if (lines.items.len == 0 and config.show_line_numbers) {
        try writer.print("1 ▏\n  ▏{c}", .{config.underline_char});
        return;
    } else if (lines.items.len == 0) {
        try writer.print("\n{c}", .{config.underline_char});
        return;
    }

    const last_line_index = lines.items.len - 1;
    const display_range = calculateDisplayRange(
        last_line_index,
        last_line_index,
        lines.items.len,
        config.context_lines,
    );

    const line_number_width = if (config.show_line_numbers)
        calculateLineNumberWidth(lines.items[display_range.end - 1].line_number)
    else
        0;

    for (lines.items[display_range.start..display_range.end], display_range.start..) |line, line_index| {
        if (config.show_line_numbers) {
            var line_num_buf: [16]u8 = undefined;
            const line_num_str = std.fmt.bufPrint(&line_num_buf, "{d}", .{line.line_number}) catch "?";

            const padding = if (line_number_width > line_num_str.len)
                line_number_width - line_num_str.len
            else
                0;

            var i: usize = 0;
            while (i < padding) {
                try writer.print(" ", .{});
                i += 1;
            }

            try writer.print("{s} ▏", .{line_num_str});
        }

        const line_content = source[line.start..line.end];
        if (config.show_line_numbers) {
            if (line_content.len > 0) {
                try writer.print(" {s}\n", .{line_content});
            } else {
                try writer.print("\n", .{});
            }
        } else {
            try writer.print("{s}\n", .{line_content});
        }

        if (line_index == last_line_index) {
            if (config.show_line_numbers) {
                var i: usize = 0;
                while (i < line_number_width) {
                    try writer.print(" ", .{});
                    i += 1;
                }
                try writer.print(" ▏ ", .{});
            }

            for (line_content) |char| {
                if (char == '\t') {
                    try writer.print("\t", .{});
                } else {
                    try writer.print(" ", .{});
                }
            }
            try writer.print("{c}\n", .{config.underline_char});
        }
    }
}

/// Highlight a region with context, omitting middle lines for long spans. Empty
/// regions show a position without an underline; bounds are clamped to source.
pub fn highlightRegion(source: []const u8, region: Region, writer: anytype, config: HighlightConfig) !void {
    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    if (source.len == 0) {
        return;
    }

    const clamped_region = Region.new(
        @min(region.start, source.len),
        @min(region.end, source.len),
    );

    // Zero-length regions show context without an underline.
    const is_zero_length = clamped_region.start >= clamped_region.end;

    var lines = try parseLines(source, allocator);
    defer lines.deinit(allocator);

    if (lines.items.len == 0) {
        try writer.print("(no lines found)\n", .{});
        return;
    }

    const affected = if (is_zero_length)
        findPositionLine(lines.items, clamped_region.start)
    else
        findAffectedLines(lines.items, clamped_region);

    if (affected.start_line == null or affected.end_line == null) {
        try writer.print("(region not found in source)\n", .{});
        return;
    }

    const display_range = calculateDisplayRange(
        affected.start_line.?,
        affected.end_line.?,
        lines.items.len,
        config.context_lines,
    );

    const line_number_width = if (config.show_line_numbers)
        calculateLineNumberWidth(lines.items[display_range.end - 1].line_number)
    else
        0;

    const region_line_count = if (affected.start_line != null and affected.end_line != null)
        affected.end_line.? - affected.start_line.? + 1
    else
        0;

    const should_truncate = !is_zero_length and region_line_count > 4;

    for (lines.items[display_range.start..display_range.end], display_range.start..) |line, line_index| {
        if (should_truncate and line_index > affected.start_line.? and line_index < affected.end_line.?) {
            if (line_index == affected.start_line.? + 1) {
                if (config.show_line_numbers) {
                    const skipped_lines = affected.end_line.? - affected.start_line.? - 1;

                    try writer.print("\n", .{});

                    var padding = line_number_width + 3;
                    while (padding > 0) {
                        try writer.print(" ", .{});
                        padding -= 1;
                    }
                    try writer.print("... {} lines ...\n", .{skipped_lines});

                    try writer.print("\n", .{});
                }
            }
            continue;
        }

        if (config.show_line_numbers) {
            var line_num_buf: [16]u8 = undefined;
            const line_num_str = std.fmt.bufPrint(&line_num_buf, "{d}", .{line.line_number}) catch "?";

            const padding = if (line_number_width > line_num_str.len)
                line_number_width - line_num_str.len
            else
                0;

            var i: usize = 0;
            while (i < padding) {
                try writer.print(" ", .{});
                i += 1;
            }

            try writer.print("{s} ▏", .{line_num_str});
        }

        const line_content = source[line.start..line.end];
        if (config.show_line_numbers) {
            if (line_content.len > 0) {
                try writer.print(" {s}\n", .{line_content});
            } else {
                try writer.print("\n", .{});
            }
        } else {
            try writer.print("{s}\n", .{line_content});
        }

        if (!is_zero_length and line_index >= affected.start_line.? and line_index <= affected.end_line.?) {
            try writeUnderline(
                writer,
                line,
                clamped_region,
                source,
                line_number_width,
                config.show_line_numbers,
                config.underline_char,
            );
        }
    }
}
