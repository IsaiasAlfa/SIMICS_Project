/* Fragmento de rv32-core.h del core segmentado.
   Solo incluye lo que agregamos para el pipeline: los registros de pipeline y
   los campos nuevos de rv32_t (fetch_pc, if_id, id_ex, ex_wb). El resto del
   archivo (includes, prototipos y los campos core, obj, pc y x) viene de la
   plantilla del curso, que no se incluye en este repositorio. */

typedef struct decoded_instruction {
        uint32 opcode;
        unsigned rd;
        uint32 funct3;
        unsigned rs1;
        unsigned rs2;
        uint32 funct7;
        uint32 imm;
} decoded_instruction_t;
typedef struct if_id_reg {
        int valid;
        uint32 pc;
        uint32 instr;
} if_id_reg_t;

typedef struct id_ex_reg {
        int valid;
        uint32 pc;
        uint32 instr;
        decoded_instruction_t decoded;
        uint32 rs1_val;
        uint32 rs2_val;
        int ebreak;
} id_ex_reg_t;

typedef struct ex_wb_reg {
        int valid;
        uint32 pc;
        uint32 next_pc;
        uint32 instr;
        decoded_instruction_t decoded;
        uint32 result;
        int write_rd;
        int ebreak;
        int illegal_instr;
} ex_wb_reg_t;

typedef struct rv32 {
        /* ... campos de la plantilla: core, obj, pc, x[32] ... */
        uint32 fetch_pc;
        if_id_reg_t if_id;
        id_ex_reg_t id_ex;
        ex_wb_reg_t ex_wb;
} rv32_t;
