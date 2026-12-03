acTzjwVo=activityVo:new()
function acTzjwVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acTzjwVo:updateSpecialData(data)
    if data~=nil then
        if data.cfg then
            require "luascript/script/config/gameconfig/tzjwCfg"
            self.acCfg = tzjwCfg[data.cfg]
            self.version=self.acCfg.version
        end
        -------------------------添砖加瓦（捐献电池+主动维修）-------------------------
        --海域基地升级维修进度(等级+经验)，全军团共享,每个军团最多40个玩家可以捐献,超出的玩家可以进行捐献或主动维修，也可以获得废电池或维修奖章，但不累积经验值，不增加维修贡献。
        --总经验数
        -- data.exp --个人经验（前端不显示）
        -- data.con维修贡献，前端不显示，仅用于排行展示

        if data.exp then--个人经验,领奖时判断用
            self.myExp = data.exp
        end
        if self.myExp == nil then
            self.myExp = 0
        end

        if data.ainfo then
            self.totalExp= tonumber(data.ainfo[1])
            self.joinNum = tonumber(data.ainfo[2])
            self.joinFlag = tonumber(data.ainfo[3])--是否参与捐献（在40个人之中）0未参与  1 参与
        end
        if self.totalExp == nil then
            self.totalExp = 0
        end
        if self.joinNum == nil then
            self.joinNum = 0
        end

        --新加道具，不进背包，活动结束清空
        if data.tzjw_p1 then--废电池
            self.prop1 = data.tzjw_p1
        end
        if self.prop1 == nil then
            self.prop1 = 0
        end

        if data.tzjw_p2 then--维修奖章
            self.prop2 = data.tzjw_p2
        end
        if self.prop2  == nil then
            self.prop2 = 0
        end

        if data.tzjw_p3 then--维修奖章
            self.prop3 = data.tzjw_p3
        end
        if self.prop3  == nil then
            self.prop3 = 0
        end

        if data.tzjw_p4 then--粽子
            self.prop4 = data.tzjw_p4
        end
        if self.prop4 == nil then
            self.prop4 = 0
        end

        if data.tzjw_p5 then--鱼
            self.prop5 = data.tzjw_p5
        end
        if self.prop5  == nil then
            self.prop5 = 0
        end

        if data.tzjw_p6 then--游泳圈
            self.prop6 = data.tzjw_p6
        end
        if self.prop6  == nil then
            self.prop6 = 0
        end

        if data.tzjw_p7 then--鸭子
            self.prop7 = data.tzjw_p7
        end
        if self.prop7  == nil then
            self.prop7 = 0
        end

        if data.tzjw_p8 then--新年币
            self.prop8 = data.tzjw_p8
        end
        if self.prop8  == nil then
            self.prop8 = 0
        end

        if data.tzjw_p9 then--第二版电池
            self.prop9 = data.tzjw_p9
        end
        if self.prop9  == nil then
            self.prop9 = 0
        end

        if data.tzjw_p10 then--第二版废电池
            self.prop10 = data.tzjw_p10
        end
        if self.prop10 == nil then
            self.prop10 = 0
        end

        if data.tzjw_p11 then--第二版废电池
            self.prop11 = data.tzjw_p11
        end
        if self.prop11 == nil then
            self.prop11 = 0
        end

        if data.tzjw_p12 then--第二版废电池
            self.prop12 = data.tzjw_p12
        end
        if self.prop12  == nil then
            self.prop12 = 0
        end

        if data.tzjw_p13 then--第二版废电池
            self.prop13 = data.tzjw_p13
        end
        if self.prop13  == nil then
            self.prop13 = 0
        end
        --海域基地维修达到指定级，当前玩家是否领取对应奖励，数据格式{0,1,0,1,1,1,0,0...}  0 未领取 1 已领取
        if data.lvr then
            self.lvReGet=data.lvr
        end
        -------------------------维修材料-------------------------
        --日常游戏玩法，有上限，每日重置
        --对应配置中：collectList
        if data.cr then
            self.dailyTaskData = data.cr--日常任务进度，数据格式{{dt1=100,dt2=300},{完成进度,领取进度}}
        end
        if data.ct then
            self.dailyTaskTs = data.ct
        end

        -------------------------维修任务-------------------------
        --链状任务，每日不重置
        if data.tr then
            self.taskData = data.tr--任务进度，数据格式{{100,1},{完成进度,领取次数}}
        end
        -------------------------维修商店-------------------------
        --道具有兑换次数，活动期间不重置，通过新加道具进行兑换
        --对应配置中：
        if data.shop then
            self.exchangeTb = data.shop
        end
    end
end