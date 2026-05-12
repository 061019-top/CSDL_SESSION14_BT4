use cntt3_session14;

delimiter //
create procedure pay_money(
	in v_patient_id int,
    in total_money decimal(18,2),
    out message varchar(100)
)
begin
	declare exit handler for sqlexception 
    begin
        rollback;
        set message = 'lỗi hệ thống';
    end;
    declare balance_user decimal(18,2); 
    
    select balance into balance_user
    from wallets
    where patient_id = v_patient_id;
    
    start transaction;
    
    update patient_invoices
    set total_due = total_due - total_money
    where patient_id = v_patient_id;
    
    update wallets
    set balance = balance - balance_user
    where patient_id = v_patient_id;
    
    
    if balance < total_money then
		set message = 'số dư ví hiện tại nhỏ hơn số tiền thanh toán.';
        rollback;
	else
		commit;
	end if;
end //
delimiter ;

set @status_message = '';

call pay_money(1, 100000, @status_message);
select @status_message;

call pay_money(2, 200000, @status_message);
select @status_message;

call pay_money(1, -50000, @status_message);
select @status_message;
