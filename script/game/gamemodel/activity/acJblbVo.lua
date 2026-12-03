acJblbVo=activityVo:new()
function acJblbVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    require "luascript/script/game/gamemodel/activity/acJblbItemVo"
	return nc
end

function acJblbVo:updateSpecialData(data)
    if data~=nil then
        if data.id then
            self.acId = tonumber(data.id) --活动id 唯一标识可以同时开多个金币礼包活动，上限5个。
        end
        if data.icon then
            self.enterIcon = math.min(tonumber(data.icon),5)--活动入口图标+banner图片
        end
        if self.enterIcon == nil then
            self.enterIcon = 1
        end
        if data.bg then
            self.lbBg = math.min(tonumber(data.bg),3)--描述文本背景图片
        end
        if self.lbBg == nil then
            self.lbBg = 1
        end
        if data.box then
            self.gift = math.min(tonumber(data.box),5)--礼包样式
        end
        if self.gift == nil then
            self.gift = 1
        end
        if data.title then
            self.acTitle = data.title
        end
        if data.desc then
            self.acDesc = data.desc
        end
        if data.type then
            self.cfgType= tonumber(data.type) --配置来源类型(1-运营上传礼包配置 2-AI生成)
        end
        if data.task then
            --活动类型(1-玩家充值指定钻石才可领取 2-玩家消耗指定钻石才可购买 3-直购礼包)
            self.acType = tonumber(data.task)
        end
        if data.lv then
            self.levelLimit = tonumber(data.lv) --等级限制，若==nil则所有等级可见
        end
        if data.vip then
            self.vipLimit = tonumber(data.vip)--vip等级限制，若==nil则所有vip可见
        end

        if data.uids and type(data.uids) == "table" then
            self.uidTb = data.uids --可见UID范围，若==nil则所有玩家可见
        end
        if data.cfg then--{礼包名字，直购:档位 钻石购买:价格 累充:需要充值数，商品，可购买或领取次数}
            self.rewardList = {}
            for i=1,SizeOfTable(data.cfg) do
                local item = acJblbItemVo:new(i)
                item:init(data.cfg[i])
                self.rewardList[i]=item
            end
        end
        if data.info and type(data.info) == "table" then
            self.rewardStatus = data.info --奖励领取/购买状态: {直购:购买次数 钻石购买:购买次数 累充:累计充值钻石数,直购:领取次数 钻石购买:没用 累充:领取次数}
        end
        self.refreshFlag = nil--充值后的刷新标识
    end
end