acSuperEquipLimitVo=activityVo:new()
function acSuperEquipLimitVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.version = 1
	return nc
end

function acSuperEquipLimitVo:updateSpecialData(data)
    if data~=nil then
        --{0,0,0,0,0,0,0,0,0} -- 9格 默认全部未开启
        if data.se then
            self.se=data.se
        end
        --抽奖消耗
        if data.cost then
            self.Cost1=data.cost
        end
        --10连折扣
        if data.cost2 then
            self.Cost2=data.cost2
        end
        --version
        if data.cfg then
            self.version=data.cfg
        end
        --目标奖励（超级装备)
        if data.getSuperEquip then
            self.getSuperEquip=data.getSuperEquip
        end
        --奖励预览
        if data.showList then
            if data.showList.p then
                for k,v in pairs(data.showList.p) do
                    for m,n in pairs(v) do
                        if m=="sp_s1" then
                            data.showList.p[k].p3331=n
                            data.showList.p[k].sp_s1=nil
                           -- G_dayin(data.showList.p)
                        end
                    end
                end
            end
            self.awardShowList=data.showList
        end
        --奖励历史
        if data.rb then
            if data.rb[1] and data.rb[1][1] and data.rb[1][1].p then
                for k,v in pairs(data.rb[1][1].p) do
                    if k=="sp_s1" then
                        data.rb[1][1].p.p3331=v
                        data.rb[1][1].p.sp_s1=nil
                    end
                end
            end
            self.awardHistory=data.rb
        end
        --奖励兑换
        if data.exchange then
            self.exchange=data.exchange
        end
        --奖励领取状态
        if data.tbuy then
            self.tbuy=data.tbuy
        end
        --是否免费
        if data.free then
            self.free=data.free
        end
        if data.sp then -- 贡献值
            self.sp=data.sp
        end
    end
end