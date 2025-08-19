`include "transaction.sv"
`include "generator.sv"
`include "driver.sv"
`include "monitor.sv"
`include "scoreboard.sv"
class environment;

generator gen;
driver driv;

mailbox #(transaction) gen2driv;
mailbox #(transaction) mon2scb;

monitor mon;
scoreboard scb;

event gen_ended;

virtual mem_intf mem_vif;
function new(virtual mem_intf mem_vif);
this.mem_vif=mem_vif;
gen2driv=new();
mon2scb=new();

gen=new(gen2driv,gen_ended);
driv=new(mem_vif,gen2driv);
mon=new(mon2scb,mem_vif);
scb=new(mon2scb);
endfunction 

task pre_test();
driv.reset();
endtask

task test ();
	fork
	gen.main();
	driv.drive();
	mon.main();
	scb.main();
	join_any
	endtask
task post_test ();
	$display("waiting for end triger\n");
	wait(gen_ended.triggered);
	$display("waiting for driv trans triger\n");
wait(gen.repeat_count ==driv.no_transaction);
	$display("waiting for scb trans trigeri gen %d and scb %d\n",gen.repeat_count,scb.no_transaction);
	
wait(gen.repeat_count <scb.no_transaction);

endtask
task run();
 pre_test();
test();
post_test();
$finish;
endtask


endclass
