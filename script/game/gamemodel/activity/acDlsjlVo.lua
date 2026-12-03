acDlsjlVo = activityVo:new()

function acDlsjlVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.lastTime = base.serverTime
    require "luascript/script/config/gameconfig/dlsjlCfg"
    acDlsjlVoApi:initData()
    return nc
end

function acDlsjlVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            if not self.acCfg then
                self.acCfg = dlsjlCfg["cfg"..data.cfg]
                self.appear = self.acCfg.version
            end
        end

        if data.t and data.t > 0 then -- 当天的临晨时间戳跨天清除数据
            self.lastTime=data.t
        end

        if (data.sign) then          --签到信息  -- 1已签到天数-- 2上一次签到时间 -- 3已补签次数 -- 4已领取累计礼包
            self.sign = data.sign
            acDlsjlVoApi:updateData(data.sign)
        end

        --     1,
        --     2131740924,
        --     1,
        --     [  --领取过的配置索引。这个和之前的签到数据不同了。之前存的索引=1 现在这里面的值是领取过的索引
        --         1,
                
        --     ]
        -- ],
    end
end


