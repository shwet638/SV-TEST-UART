class monitor;
	
mailbox #(transaction) mon2scb;
virtual mem_intf mem_vif;

function new( mailbox #(transaction) mon2scb,virtual mem_intf mem_vif);

this.mem_vif=mem_vif;
this.mon2scb=mon2scb;
endfunction 
task main;
forever begin 
	transaction trans;	
	trans=new();			
	@(posedge mem_vif.clk);
	wait(mem_vif.monitor_cb.rd_en || mem_vif.monitor_cb.wr_en);
	trans.addr=mem_vif.monitor_cb.addr;
	trans.wr_en=mem_vif.monitor_cb.wr_en;
	trans.wdata=mem_vif.monitor_cb.wdata;
	if(mem_vif.monitor_cb.rd_en)begin 
	$display("monitor read" );
	trans.rd_en=mem_vif.monitor_cb.rd_en;
	@(posedge mem_vif.clk);
	@(posedge mem_vif.clk);
	$display("trans rdata monitor rdata %0h \n",mem_vif.monitor_cb.rdata);
	trans.rdata=mem_vif.monitor_cb.rdata;
	end
	mon2scb.put(trans);
	end

endtask
endclass
