acFirstRechargeVo=activityVo:new()

function acFirstRechargeVo:updateSpecialData(data)
    if self.c < 0 then
        self.over = true
    else
        self.over = false
    end
    if data.value then
        self.value=data.value
    end

end