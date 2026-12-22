// Resets of both domains in the middle of the traffic of af_demo_test: with the FIFO full, partly filled and empty.
// The traffic goes on during and after the reset.
class af_reset_test extends af_base_test;

  `uvm_component_utils(af_reset_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    virtual afifo_if vif = env_h.agent.wr_driver.vif;
    int unsigned at[5] = '{30, 65, 40, 90, 60};   // write clocks before each reset
    af_phase_seq wr_s, rd_s, dr_s;
    wr_s = af_demo_seq::wr_phases();
    rd_s = af_demo_seq::rd_phases();
    dr_s = af_demo_seq::drain();
    phase.raise_objection(this, "af test running");
    fork
      wr_s.start(env_h.agent.wr_sequencer);
      rd_s.start(env_h.agent.rd_sequencer);
      begin
        wait (vif.reset_done);
        foreach (at[i]) begin
          repeat (at[i]) @(negedge vif.wr_clk);   // never at a rising edge of rd_clk with the periods used here
          vif.do_reset();
        end
      end
    join
    dr_s.start(env_h.agent.rd_sequencer);
    repeat (20) @(posedge vif.rd_clk);
    phase.drop_objection(this, "af test done");
  endtask

endclass
