acFtlbVo = activityVo:new()

function acFtlbVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acFtlbVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            require "luascript/script/config/gameconfig/ftlbCfg"
            self.acCfg = ftlbCfg["cfg"..data.cfg]
        end
        if data.item then
            self.myFtb = data.item.ftlb_p1
            self.mySp = {}
            self.myDkj = {}
            local discountTb = acFtlbVoApi:getDiscountPropList()
            for k,v in pairs(discountTb)do -- acFtlbDialog里都是直接调用的myDkj，导致myDkj无法优化数据结构，之前都是按index为索引存的，没有用pid或者pkey，恶心死了
                self.myDkj[k] = data.item["ftlb_"..v.key] or 0
            end
            local fragmentCfg = acFtlbVoApi:getFragmentPropList()
            for k,v in pairs(fragmentCfg)do
                self.mySp[v.key] = data.item["ftlb_"..v.key] or 0
            end
        end
        if data.task then
            self.taskList = data.task
        end
        if data.shop then
            self.buyTimes = data.shop
        end
        if data.bflag then
            self.gotBig = data.bflag>0
        end
        if data.discountList then
            self.discountList = data.discountList
        end
    end
end