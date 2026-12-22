typedef enum {OP_SEND, OP_CLK, OP_RESET} ch_op_e;

// One operation of the driver: send a word after `gap` idle source clocks, or change the clock periods
class ch_tlm extends uvm_sequence_item;

  `uvm_object_utils(ch_tlm)

  ch_op_e      op;
  bit [31:0]   data;
  int unsigned gap;           // OP_SEND: idle source clocks before src_valid. OP_RESET: source clocks before the reset
  real         src_period;    // OP_CLK
  real         dst_period;

  function new(string name = "ch_tlm");
    super.new(name);
  endfunction

  function string convert2string();
    if (op == OP_RESET) return $sformatf("RESET after %0d source clocks", gap);
    return (op == OP_SEND) ? $sformatf("SEND data=0x%08h gap=%0d", data, gap)
                           : $sformatf("CLK src=%0.1f dst=%0.1f", src_period, dst_period);
  endfunction

endclass

// Event seen by the monitor: an accepted word (source domain) or a delivered word (destination domain)
class ch_evt extends uvm_object;

  `uvm_object_utils(ch_evt)

  bit          rst;           // both domains go into reset, the other fields are not used
  bit          deliver;       // 0: accept, 1: deliver
  bit [31:0]   data;
  int unsigned dst_edges;     // destination edges counted so far (at the event)
  int unsigned ratio_cls;     // accept only: 0 dst much faster, 1 faster, 2 equal, 3 slower, 4 much slower
  bit          waited;        // accept only: src_valid was 1 while src_ready was 0

  function new(string name = "ch_evt");
    super.new(name);
  endfunction

endclass
