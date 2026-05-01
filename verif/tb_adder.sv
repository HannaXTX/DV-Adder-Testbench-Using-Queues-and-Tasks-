module tb_adder;

  localparam WIDTH = 8;
  int size = 100;

  logic clk = 0;
  logic reset;
  logic [WIDTH-1:0] in1,in2;
  logic [WIDTH:0] sum;

  logic [WIDTH-1:0] in_q1[$];
  logic [WIDTH-1:0] in_q2[$];
  logic [WIDTH:0] expected_q[$];
  logic [WIDTH:0] out_q[$];
  
  
  logic [WIDTH-1:0] val1;
  logic [WIDTH-1:0] val2;
  logic [WIDTH:0] exp;
  logic [WIDTH:0] out;


  int err = 0;

  adder #(.WIDTH(WIDTH)) dut(.clk(clk),.reset(reset), .in1(in1),.in2(in2),.sum(sum));

  always #5 clk = ~clk;

  initial begin
    
  $fsdbDumpfile("waves.fsdb");
  $fsdbDumpvars(0, tb_adder);
    
    reset = 1;
    repeat (1) @(posedge clk);
    reset = 0;
    
  
    for (int i=0;i<size;i++) begin
      val1 = $urandom_range(0,8'hFF);
      val2 = $urandom_range(0,8'hFF);
      in_q1.push_back(val1);
      in_q2.push_back(val2);
      expected_q.push_back(val1+val2);
    end

    fork
      driver();
      monitor();
      checker();
    join
        

  end

  task driver();
    wait (reset==0);
   
    while (in_q1.size() > 0) begin
      @(posedge clk);
      in1 = in_q1.pop_front();  
      in2 = in_q2.pop_front();
    end
  endtask
  
  task monitor();
    wait (reset==0);
    repeat (5) @(posedge clk);
    repeat (size) begin
      @(posedge clk);
      out_q.push_back(sum);
    end
  endtask
  

task checker();


  repeat (size) begin
    wait (out_q.size() > 0);

    exp = expected_q.pop_front();
    out = out_q.pop_front();

    if (exp != out) begin
      err++;
      $display("Mismatch: exp=%0d, out=%0d", exp, out);
    end
  end

  if (err)
    $display("FAIL (%0d errors)", err);
  else
    $display("PASS");

  $finish;
endtask

    

endmodule