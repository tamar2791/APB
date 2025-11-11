class apb_base_seq extends uvm_sequence #(apb_packet);

    `uvm_object_utils(apb_base_seq)

    rand int count_seq;

    function new(string name = "apb_base_seq");
        super.new(name);
    endfunction

    task pre_body();
        uvm_phase phase;
        `ifdef UVM_VERSION_1_2
            phase = get_starting_phase();
        `else
            phase = starting_phase;
        `endif
        if(phase)begin
            phase.raise_objection(this, get_type_name());
            `uvm_info(get_type_name(), "raise objection", UVM_MEDIUM)
        end
    endtask : pre_body

    task body();
        apb_packet pkt;
        count_seq = (randomize() with { count_seq inside {[1:20]}; }) ? count_seq : count_seq;
        for (int i = 0; i < count_seq; i++) begin
            pkt = apb_packet::type_id::create("pkt");
            assert(pkt.randomize() with { addr inside {[0:255]}; });
            `uvm_do(pkt)
        end
    endtask

    task post_body();
        uvm_phase phase;
        `ifdef UVM_VERSION_1_2
            phase = get_starting_phase();
        `else
            phase = starting_phase;
        `endif
        if(phase)begin
            phase.drop_objection(this, get_type_name());
            `uvm_info(get_type_name(), "drop objection", UVM_MEDIUM)
        end
    endtask : post_body
endclass