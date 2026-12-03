acCleanmirrorVo = activityVo:new()

function acCleanmirrorVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acCleanmirrorVo:updateSpecialData(data)
	if data~=nil then
        print_r(data,"acCleanmirrorVo")

        if data.cost1 then -- 单抽花费
            self.cost1 = data.cost1
        end

        if data.cost2 then -- 多抽花费
            self.cost2 = data.cost2
        end

        if data.t then
            self.t = data.t
        end

        if data.lightNum then----需要清理个数
            self.lightNum = data.lightNum
        end

        if data.exchangeNum1 then----A兑换B比例（兑换一个需求数量）
            self.exchangeNum1 = data.exchangeNum1
        end

        if data.exchangeNum2 then----B兑换A比例（一个兑换X个A组魂魄）
            self.exchangeNum2 = data.exchangeNum2
        end

        if data.exCost1 then----A兑换B价格
            self.exCost1 = data.exCost1
        end

        if data.exCost2 then----B兑换A价格
            self.exCost2 = data.exCost2
        end

        if data.exLimit then----活动期间兑换次数限制
            self.exLimit = data.exLimit
        end

        if data.heroA then----A组将领
            self.heroA = data.heroA
        end

        if data.heroB then----B组将领
            self.heroB = data.heroB
        end

        if data.rewardTb and data.rewardTb.pool1 then --普通奖池
            self.pool1 = data.rewardTb.pool1
        end

        if data.rewardTb and data.rewardTb.pool2 then --大奖奖池
            self.pool2 = data.rewardTb.pool2
        end
        --------------------------------

        if data.l1 then -- ---- 擦拭进度---0未清除掉 1已清除掉
            self.l1 = data.l1
        end

        if data.rt then -----兑换零点刷新时间（根据该值与当前零点比较 确定兑换次数是否重置）
            self.rt = data.rt
        end

        if data.ex then --------当天兑换的次数
            self.ex = data.ex
        end
    end
end