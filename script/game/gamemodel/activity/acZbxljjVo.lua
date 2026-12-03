acZbxljjVo = activityVo:new()
function acZbxljjVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    require "luascript/script/config/gameconfig/zbxljjCfg"
    self.initLocalCfg = 0 -- 是否已加载本地配置
    
    return nc
end

function acZbxljjVo:updateSpecialData(data)
    if data ~= nil then
        print_r(data, "acZbxljjVo")
        
        if(data.cfg and zbxljjCfg["cfg"..data.cfg] and self.initLocalCfg == 0)then
            local cfg = zbxljjCfg["cfg"..data.cfg]
            
            --参与普通基金消耗钻石数
            self.cost1 = cfg.cost1
            --参与特级基金消耗钻石数
            self.cost2 = cfg.cost2
            --普通基金返利钻石
            self.rebateGems1 = cfg.rebateGems1
            --特级基金返利钻石
            self.rebateGems2 = cfg.rebateGems2
            --普通基金的装备大师洗练次数返利列表
            self.giftList1 = cfg.giftList1
            --特级基金的装备大师洗练次数返利列表
            self.giftList2 = cfg.giftList2
            --参与等级限制（因为装备大师40级才解锁）
            self.levelLimit = cfg.levelLimit
            
            self.initLocalCfg = 1
        end
        
        --------------------------------------
        -- 基础训练次数
        if data.c then
            self.pro1 = data.c
        end
        
        -- 基础基金任务 --0,1,2 未完成/可领取/已领取
        if data.base then
            self.user1 = data.base
        end
        
        -- 特级基金任务 --0,1,2 未完成/可领取/已领取
        if data.super then
            self.user2 = data.super
        end
        
        --高级训练次数
        if data.v then
            self.pro2 = data.v
        end
        
        -- [
        -- 0,  --基础基金  0未买1已买
        -- 1   --特级基金
        -- ]
        if data.hold then
            self.hold = data.hold[1]
        end
    end
end

function acZbxljjVo:resetData()
    self.v = 0
end
