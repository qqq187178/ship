acJbtbVo = activityVo:new()

function acJbtbVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acJbtbVo:updateSpecialData(data)
	if data ~= nil then
        --数据结构
        -- self.rechargeTb={}--累计充值集合{累计充值金额,累计充值领奖次数}
        -- self.ticketNum=0--当前剩余的许可证数

        -- self.poolId=0--当前奖池id
        -- self.poolTb={}--当前奖池{第n次探宝获得的奖励}注意，奖池中奖励的位置跟牌号没关系，只跟第几次抽取有关系
        -- self.lotteryTb={}--抽奖信息{第1次抽取第几号牌，第n次抽取第几号牌}
        -- self.lotteryNum=0--本轮抽奖次数
        -- self.doublePos=0--双倍奖励第几次抽奖可得
        -- self.lotteryState=0--刷新奖池后是否开始抽奖 0 未开始  1已点击开始

        -- self.refreshNum=0--当前的刷新次数
        -- self.refreshResetTs=0--刷新次数重置时间戳

        if data.cfg then
            self.version = data.cfg
            
            require "luascript/script/config/gameconfig/jbtbCfg"
            self.acCfg = jbtbCfg["cfg"..data.cfg]

            self.appear=self.acCfg.appear
        end
        --充值
        if data.gold and type(data.gold) == "table" then
            self.rechargeTb=data.gold
        end
        --抽奖
        if data.ticket and type(data.ticket) == "number" then
            self.ticketNum = data.ticket
        end
        if data.pid and type(data.pid) == "number" then
            self.poolId = data.pid
        end
        if data.pool and type(data.pool) == "table" then
            self.poolTb=data.pool
        end
        if data.rdnum and type(data.rdnum) == "table" then
            self.lotteryTb=data.rdnum
        end
        if data.epicycle and type(data.epicycle) == "number" then
            self.lotteryNum = data.epicycle
        end
        if data.double and type(data.double) == "number" then
            self.doublePos = data.double
        end
        if data.state and type(data.state) == "number" then
            self.lotteryState = data.state
        end

        --刷新
        if data.ref and type(data.ref) == "number" then
            self.refreshNum = data.ref
        end
        if data.t and type(data.t) == "number" then
            self.refreshResetTs = data.t
        end
    end
end