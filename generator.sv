class generator ;
rand transaction trans;
mailbox #(transaction)  gen2driv;
event ended;
int repeat_count;
function new(mailbox #(transaction) gen2driv,event ended);
this.gen2driv=gen2driv;
this.ended=ended;
endfunction 
	task main();
		repeat(repeat_count) begin 
		trans=new();
		if(!trans.randomize())
		$fatal("GEN:: trans randomization failed");
		gen2driv.put(trans);
		end
		-> ended;

	endtask
endclass
