
with Ada.Text_IO;              use Ada.Text_IO;
with Ada.Numerics.Float_Random;
 
procedure Thread_Lab4_Ada is
 
   Num_Philosophers : constant Positive := 5;
   Eating_Times     : constant Positive := 10;
   Eating_Capacity  : constant Positive := 2;  
   Room_Capacity    : constant Positive := 4;  
   Repeat_Num       : constant Positive := 15;
 
   protected type Fork is
      entry   Pick_Up;
      procedure Put_Down;
   private
      In_Use : Boolean := False;
   end Fork;
 
   protected body Fork is
      entry Pick_Up when not In_Use is
      begin
         In_Use := True;
      end Pick_Up;
 
      procedure Put_Down is
      begin
         In_Use := False;
      end Put_Down;
   end Fork;
 
   
   protected type Counting_Semaphore (Capacity : Positive) is
      entry   Acquire;
      procedure Release;
   private
      Count : Natural := Capacity;
   end Counting_Semaphore;
 
   protected body Counting_Semaphore is
      entry Acquire when Count > 0 is
      begin
         Count := Count - 1;
      end Acquire;
 
      procedure Release is
      begin
         Count := Count + 1;
      end Release;
   end Counting_Semaphore;
 
   function To_S (N : Integer) return String is
      S : constant String := Integer'Image (N);
   begin
      if S (S'First) = ' ' then
         return S (S'First + 1 .. S'Last);
      else
         return S;
      end if;
   end To_S;
 
   procedure Sleep_Random
     (Gen    : in out Ada.Numerics.Float_Random.Generator;
      Min_Ms :        Natural;
      Max_Ms :        Natural)
   is
      Ms : constant Float :=
        Float (Min_Ms) +
        Ada.Numerics.Float_Random.Random (Gen) * Float (Max_Ms - Min_Ms);
   begin
      delay Duration (Ms / 1000.0);
   end Sleep_Random;
 
 
   procedure First_Solution is
 
      Forks : array (0 .. 4) of Fork;
 
      task type Philosopher (Id : Natural);
 
      task body Philosopher is
         Right_Id, Left_Id : Natural;
         Gen : Ada.Numerics.Float_Random.Generator;
      begin
         Ada.Numerics.Float_Random.Reset (Gen);
 
         if Id = 4 then
            Right_Id := (Id + 1) mod 5; 
            Left_Id  := Id;               
         else
            Right_Id := Id;
            Left_Id  := (Id + 1) mod 5;
         end if;
 
         for I in 1 .. Eating_Times loop
 
            Put_Line ("Philosopher " & To_S (Id) & " is thinking " & To_S (I) & " times");
            Sleep_Random (Gen, 100, 500);
 
            Forks (Right_Id).Pick_Up;
            Forks (Left_Id).Pick_Up;
 
            Put_Line ("Philosopher " & To_S (Id) & " is eating " & To_S (I) & " times");
            Sleep_Random (Gen, 100, 400);
 
            Forks (Left_Id).Put_Down;
            Forks (Right_Id).Put_Down;
 
         end loop;
      end Philosopher;
 
      P0 : Philosopher (0);
      P1 : Philosopher (1);
      P2 : Philosopher (2);
      P3 : Philosopher (3);
      P4 : Philosopher (4);
 
   begin
      null;  
   end First_Solution;
 
 
   procedure Second_Solution is
 
      Forks  : array (0 .. 4) of Fork;
 
      Waiter : Counting_Semaphore (Eating_Capacity);
 
      task type Philosopher_Waiter (Id : Natural);
 
      task body Philosopher_Waiter is
         Right_Id : constant Natural := Id;
         Left_Id  : constant Natural := (Id + 1) mod 5;
         Gen      : Ada.Numerics.Float_Random.Generator;
      begin
         Ada.Numerics.Float_Random.Reset (Gen);
 
         for I in 1 .. Eating_Times loop
 
            Put_Line ("Philosopher " & To_S (Id) & " is thinking " & To_S (I) & " times");
            Sleep_Random (Gen, 100, 500);
 
            Put_Line ("Philosopher " & To_S (Id) & " asks the waiter for permission to eat");
            Waiter.Acquire;
 
            Forks (Right_Id).Pick_Up;
            Forks (Left_Id).Pick_Up;
 
            Put_Line ("Philosopher " & To_S (Id) & " is eating " & To_S (I) & " times");
            Sleep_Random (Gen, 100, 400);
 
            Forks (Left_Id).Put_Down;
            Forks (Right_Id).Put_Down;
 
            Put_Line ("Philosopher " & To_S (Id) & " informs the waiter that it has finished eating");
            Waiter.Release;
 
         end loop;
      end Philosopher_Waiter;
 
      P0 : Philosopher_Waiter (0);
      P1 : Philosopher_Waiter (1);
      P2 : Philosopher_Waiter (2);
      P3 : Philosopher_Waiter (3);
      P4 : Philosopher_Waiter (4);
 
   begin
      null;
   end Second_Solution;
 
 
   procedure Third_Solution is
 
      Forks : array (0 .. 4) of Fork;
 
      Room : Counting_Semaphore (Room_Capacity);
 
      task type Philosopher_Four (Id : Natural);
 
      task body Philosopher_Four is
         Right_Id, Left_Id : Natural;
         Gen : Ada.Numerics.Float_Random.Generator;
      begin
         Ada.Numerics.Float_Random.Reset (Gen);
 
         if Id = 4 then
            Right_Id := (Id + 1) mod 5;
            Left_Id  := Id;
         else
            Right_Id := Id;
            Left_Id  := (Id + 1) mod 5;
         end if;
 
         for I in 1 .. Eating_Times loop
 
            Put_Line ("Philosopher " & To_S (Id) & " is thinking " & To_S (I) & " times");
            Sleep_Random (Gen, 100, 500);
 
            Put_Line ("Philosopher " & To_S (Id) &
                      " is waiting until a maximum of 3 philosophers are eating");
            Room.Acquire;
 
            Forks (Right_Id).Pick_Up;
            Forks (Left_Id).Pick_Up;
 
            Put_Line ("Philosopher " & To_S (Id) & " is eating " & To_S (I) & " times");
            Sleep_Random (Gen, 100, 400);
 
            Forks (Left_Id).Put_Down;
            Forks (Right_Id).Put_Down;
 
            Put_Line ("Philosopher " & To_S (Id) &
                      " informs the room that it has finished eating");
            Room.Release;
 
         end loop;
      end Philosopher_Four;
 
      P0 : Philosopher_Four (0);
      P1 : Philosopher_Four (1);
      P2 : Philosopher_Four (2);
      P3 : Philosopher_Four (3);
      P4 : Philosopher_Four (4);
 
   begin
      null;
   end Third_Solution;
 
begin
   for I in 1 .. Repeat_Num loop
      Put_Line ("---------------------------------------------First Solution. Repeat number " & To_S (I) & 
      "---------------------------------------------");
      First_Solution;
   end loop;
 
   for I in 1 .. Repeat_Num loop
      Put_Line ("---------------------------------------------Second Solution. Repeat number " & To_S (I) & 
      "---------------------------------------------");
      Second_Solution;
   end loop;
 
   for I in 1 .. Repeat_Num loop
      Put_Line ("---------------------------------------------Third Solution. Repeat number " & To_S (I) & 
      "---------------------------------------------");
      Third_Solution;
   end loop;
end Thread_Lab4_Ada;
