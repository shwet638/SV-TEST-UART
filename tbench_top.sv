`include "mem_intf.sv"
`include "test.sv"
module tbench_top;

bit clk,reset;

always #5 clk=~clk;

initial begin 
	reset=1;
	#5 reset =0;
end
mem_intf intf(clk,reset);
 memory DUT (
    .clk(intf.clk),
    .reset(intf.reset),
    .addr(intf.addr),
    .wr_en(intf.wr_en),
    .rd_en(intf.rd_en),
    .wdata(intf.wdata),
    .rdata(intf.rdata)
   ); 
test t1(intf);

initial begin 
 	$dumpfile("dump.vcd");
	$dumpvars;
end





endmodule
