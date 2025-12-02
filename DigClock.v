`timescale 1ns / 1ps


module TopMultSeg(Clock, resetSW, Resetn, Treset, SegCout, AN);
    input Clock;
    input resetSW;
    input Resetn;
    input Treset;
    output [6:0] SegCout;
    output [7:0] AN;
    
    
    wire  counter;
    wire  clk05pattern;
    wire [1:0] counterMux;
    
    // Instantiate faster clock (400 Hz)
    fasterClkGen faster(.clk(Clock), .outsignal(counter));
    
    // Instantiate slower clock (1 Hz)
    slowerClkGen slower(.clk(Clock),.resetSW(resetSW),.outsignal(clk05pattern));
    
    // Instantiate counter for the faster clock
    Twocounter TwoC(.Resetn(Resetn),.Clock(counter),.E(1),.Q(counterMux));
    
    
    wire [5:0] INsec, INmin;
    TimeCounter (.Tclk(clk05pattern), .Treset(Treset), .TimeoutS(INsec), .TimeoutM(INmin));
    
   
    wire [6:0] D1, D2, D3, D4;
    // Instantiate unit for converting digits
    DigitSeparator separator(.INsec(INsec), .INmin(INmin), .D1(D1), .D2(D2), .D3(D3), .D4(D4));
    
    // Instantiate pattern control
    wire [6:0] Tpat1, Tpat2, Tpat3, Tpat4;
    patgen1 pat1(.Dout(D4), .pattern(Tpat1));
    patgen2 pat2(.Dout(D3), .pattern(Tpat2));
    patgen3 pat3(.Dout(D2), .pattern(Tpat3));
    patgen4 pat4(.Dout(D1), .pattern(Tpat4));
    
    
    // Instantiate multiplexer
    ANmux ANm( .Sel(counterMux), .pat1(Tpat1), .pat2(Tpat2), .pat3(Tpat3), .pat4(Tpat4), .patSeg(SegCout), .AN(AN));
endmodule


// Module set for activating 4 segments at a time
module ANmux (Sel, pat1, pat2, pat3, pat4, patSeg, AN);
input [1:0] Sel;
input [6:0] pat1, pat2, pat3, pat4;
output reg [6:0] patSeg;
output reg [7:0] AN;

//Continuously cycle between the four displays at at very fast pace
always @*
begin
    case(Sel)
        default:                    
            begin
            patSeg = 7'b0000000;
            AN = 8'b11111111;
            end
        2'b00:
            begin
            patSeg = pat1;
            AN = 8'b11111110;
            end
        2'b01:
            begin
            patSeg = pat2;
            AN = 8'b11111101;
            end
        2'b10:
            begin
            patSeg = pat3;
            AN = 8'b11111011;
            end
        2'b11:
            begin
            patSeg = pat4;
            AN = 8'b11110111;
            end                                            
    endcase
end
endmodule

module TimeCounter (Tclk, Treset, TimeoutS, TimeoutM);
input Tclk;
input Treset;
output reg [5:0] TimeoutS;
output reg [5:0] TimeoutM;
reg [5:0] Sec1;
reg [5:0] Min1;

always @(posedge Tclk)
begin
    if (Treset)
        begin
            Sec1 = 0;
            Min1 = 0;
        end
    else if (Sec1 == 60)
    begin
        Sec1 <= 0;
        Min1 <= Min1 + 1;
    end
    else
    begin
        Sec1 <= Sec1 + 1;
    end
 
    TimeoutS <= Sec1;
    TimeoutM <= Min1;
end                      
endmodule

module DigitSeparator (INsec, INmin, D1, D2, D3, D4);
input [5:0] INsec;
input [5:0] INmin;
output reg [6:0] D1, D2, D3, D4;


always @*
begin
    D4 = INsec % 10;            //Seconds one's place
    D3 = (INsec / 10) % 10;     //Seconds ten's place
    D2 = INmin % 10;            //Minutes one's place
    D1 = (INmin /10) % 10;      //Minutes ten's place
end
endmodule


//Pattern Generation Set: Individual pattern generators for customized sequences
module patgen1 (Dout, pattern);
input [6:0] Dout;
output reg [6:0] pattern;

    always @(*)
    begin
        case (Dout)
            default: pattern <= 7'b1111111;  //OFF
            7'd0: pattern <= 7'b1000000;     //0
            7'd1: pattern <= 7'b1111001;     //1
            7'd2: pattern <= 7'b0100100;     //2
            7'd3: pattern <= 7'b0110000;     //3
            7'd4: pattern <= 7'b0011001;     //4
            7'd5: pattern <= 7'b0010010;     //5
            7'd6: pattern <= 7'b0000010;     //6
            7'd7: pattern <= 7'b1111000;     //7
            7'd8: pattern <= 7'b0000000;     //8
            7'd9: pattern <= 7'b0010000;     //9
        endcase
    end
endmodule

module patgen2 (Dout, pattern);
input [6:0] Dout;
output reg [6:0] pattern;

    always @(*)
    begin
        case (Dout)
            default: pattern <= 7'b1111111;  //OFF
            7'd0: pattern <= 7'b1000000;     //0
            7'd1: pattern <= 7'b1111001;     //1
            7'd2: pattern <= 7'b0100100;     //2
            7'd3: pattern <= 7'b0110000;     //3
            7'd4: pattern <= 7'b0011001;     //4
            7'd5: pattern <= 7'b0010010;     //5
            7'd6: pattern <= 7'b0000010;     //6
            7'd7: pattern <= 7'b1111000;     //7
            7'd8: pattern <= 7'b0000000;     //8
            7'd9: pattern <= 7'b0010000;     //9
        endcase
    end
endmodule

module patgen3 (Dout, pattern);
input [6:0] Dout;
output reg [6:0] pattern;

    always @(*)
    begin
        case (Dout)
            default: pattern <= 7'b1111111;  //OFF
            7'd0: pattern <= 7'b1000000;     //0
            7'd1: pattern <= 7'b1111001;     //1
            7'd2: pattern <= 7'b0100100;     //2
            7'd3: pattern <= 7'b0110000;     //3
            7'd4: pattern <= 7'b0011001;     //4
            7'd5: pattern <= 7'b0010010;     //5
            7'd6: pattern <= 7'b0000010;     //6
            7'd7: pattern <= 7'b1111000;     //7
            7'd8: pattern <= 7'b0000000;     //8
            7'd9: pattern <= 7'b0010000;     //9
        endcase
    end
endmodule

module patgen4 (Dout, pattern);
input [6:0] Dout;
output reg [6:0] pattern;

    always @(*)
    begin
        case (Dout)
            default: pattern <= 7'b1111111;  //OFF
            7'd0: pattern <= 7'b1000000;     //0
            7'd1: pattern <= 7'b1111001;     //1
            7'd2: pattern <= 7'b0100100;     //2
            7'd3: pattern <= 7'b0110000;     //3
            7'd4: pattern <= 7'b0011001;     //4
            7'd5: pattern <= 7'b0010010;     //5
            7'd6: pattern <= 7'b0000010;     //6
            7'd7: pattern <= 7'b1111000;     //7
            7'd8: pattern <= 7'b0000000;     //8
            7'd9: pattern <= 7'b0010000;     //9
        endcase
    end
endmodule


//Clock & Counter Set (Faster clock at 400Hz, Slower clock at 1Hz, and a 2-bit counter to hit four displays
module fasterClkGen(clk, outsignal);
input clk;
output outsignal;
reg [26:0] counter;
reg outsignal;
always @ (posedge clk)
begin
counter = counter +1;
if (counter == 250_000) //250,000 for 400Hz
begin
outsignal=~outsignal;
counter =0;
end
end
endmodule

module Twocounter (Resetn, Clock, E, Q);
input Resetn, Clock, E;
output reg [1:0] Q;
always @(negedge Resetn, posedge Clock)
if (!Resetn)
Q <= 0;
else if (E)
Q <= Q + 1;
endmodule

module slowerClkGen(clk, resetSW, outsignal);
input clk;
input resetSW;
output outsignal;
reg [27:0] counter;
reg outsignal;
always @ (posedge clk)
begin
if (resetSW)
begin
counter=0;
outsignal=0;
end
else
begin
counter = counter +1;
if (counter == 10_000_000) //100,000,000 for 0.5Hz, then lower for faster clock for demo
begin
outsignal=~outsignal;
counter =0;
end
end
end
endmodule