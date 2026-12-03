acSyzsVo = activityVo:new()
function acSyzsVo:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/config/gameconfig/syzsCfg"
    return nc
end

function acSyzsVo:updateSpecialData(data)
    if data ~= nil then
        if data.cfg then
            self.version = data.cfg
            self.acCfg = syzsCfg["cfg"..data.cfg]
        end

        if data.tk then
            self.tk =data.tk--任务状态
        end
        if data.syzs_a1 then
            self.syzs_a1 =data.syzs_a1--代币数量
        end
        if data.i then
            self.i =data.i--奖池索引
        end
        if data.task then
            self.task =data.task--任务状态  1任务进度 2已领取次数
        end
        if data.canget then
            self.canget =data.canget--当前可领取钻石数
        end
        if data.received then
            self.received =math.ceil(data.received)--钻石进度
        end
        if data.act then
            self.act =data.act--是否激活 1为激活 0为未激活
        end
        if data.p then
            self.p =data.p--当前奖池,0为首次返利 1代币奖池 2钻石奖池
        end
        if data.buynum then
            self.buynum =data.buynum--已购买的代币数
        end
        
    end
end
