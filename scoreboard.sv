class scoreboard;

mailbox #(transaction) mon2scb;
int no_transaction;
bit [7:0] mem [4];
function new( mailbox #(transaction) mon2scb);
this.mon2scb=mon2scb;
foreach(mem[i])begin
 mem[i]=8'hff;
end

endfunction

task main;
	transaction trans;
		
	forever begin 
	#5;
	mon2scb.get(trans);
	if(trans.rd_en) begin
	$display("transaction read number %d",no_transaction);
	no_transaction++;
	if(mem[trans.addr]!=trans.rdata)begin 
	$error("[FAIL] Addr = %0h,\n \t Data :: Expected = %0h Actual = %0h", trans.addr,mem[trans.addr],trans.rdata);
	end
	else 
	$display("[PASS] Addr %0h, \n \t DATA:: Expected %0h,Actual = %0h",trans.addr,mem[trans.addr],trans.rdata);
	end
	else if (trans.wr_en)begin 
		no_transaction++;
		mem[trans.addr]=trans.wdata;
//		$display("stored incoming %0h at %0h now %0h\n",trans.wdata,trans.addr,mem[trans.addr]);
	end
end
endtask
endclass
