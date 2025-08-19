`define DRIV_IF mem_vif.driver_cb
class driver;

virtual mem_intf mem_vif;
mailbox  #(transaction) gen2driv;
function new( virtual mem_intf mem_vif , mailbox #(transaction) gen2driv);
this.mem_vif=mem_vif;
this.gen2driv=gen2driv;
endfunction
int no_transaction;
task reset;
	wait(mem_vif.reset);
	$display("-----DRIVER RESTARTED-----");
	`DRIV_IF.wr_en<=0;
	`DRIV_IF.rd_en<=0;
	`DRIV_IF.addr<=0;
	`DRIV_IF.wdata<=0;
	wait(!mem_vif.reset);
	$display("-------DRIVER RESET ENDED-----");
endtask

task drive;
	forever begin 
		transaction trans;
		gen2driv.get(trans);
		mem_vif.driver_cb.wr_en<=0;
		mem_vif.driver_cb.rd_en<=0;
		$display("----DRIVER TRANSFER: %0d -----",no_transaction);
		@(posedge mem_vif.clk);
		mem_vif.driver_cb.addr<=trans.addr;
		if(trans.wr_en) begin 
		mem_vif.driver_cb.wr_en<=trans.wr_en;
		mem_vif.driver_cb.wdata<=trans.wdata;
		$display("\t ADDR= %0h \t WDATA= %0h",trans.addr , trans.wdata);
		@(posedge mem_vif.clk);
		end
		if(trans.rd_en) begin 
		mem_vif.driver_cb.rd_en<=trans.rd_en;
		@(posedge mem_vif.clk);
		mem_vif.driver_cb.rd_en<=0;
		@(posedge mem_vif.clk);
		trans.rdata<=mem_vif.driver_cb.rdata;
		$display("\t ADDR = %0h \t RDATA= %0h ",trans.addr,`DRIV_IF.rdata);
		end
		
		$display("-----------------------------------------");
		no_transaction++;
	end
endtask
		




	
		

endclass
