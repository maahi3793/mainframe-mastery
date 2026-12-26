identification division.
program-id. VS02FIX.
environment division.
input-output section.
file-control.
    select seed-file assign to SEEDROWS
        organization is line sequential.
    select bank-file assign to BANKKSDS
        organization is indexed
        access mode is dynamic
        record key is bank-key
        file status is bank-status.
data division.
file section.
fd seed-file.
01 seed-row pic x(34).
fd bank-file.
01 bank-row.
   05 bank-key pic x(5).
   05 filler pic x(29).
working-storage section.
01 action-name pic x(7).
01 bank-status pic xx.
01 end-of-seed pic 9 value 0.
procedure division.
    accept action-name from command-line
    evaluate action-name
        when "seed"
            open input seed-file
            open output bank-file
            perform check-status
            perform until end-of-seed = 1
                read seed-file
                    at end move 1 to end-of-seed
                    not at end
                        move seed-row to bank-row
                        write bank-row
                        perform check-status
                end-read
            end-perform
            close seed-file
        when "inspect"
            open input bank-file
            perform check-status
            perform until bank-status = "10"
                read bank-file next record
                if bank-status not = "10"
                    perform check-status
                    display bank-row
                end-if
            end-perform
        when other
            move 8 to return-code
            goback
    end-evaluate
    close bank-file
    perform check-status
    move 0 to return-code
    goback.

check-status.
    if bank-status not = "00"
        display "FIXTURE FILE STATUS " bank-status upon syserr
        move 8 to return-code
        goback
    end-if.
