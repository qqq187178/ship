acAnniversary2Vo=activityVo:new()
function acAnniversary2Vo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acAnniversary2Vo:updateSpecialData(data)
    if data~=nil then
        -- print_r(data,"acAnniversary2Vo")

        if data.rewardTb and data.rewardTb.career then -- 航海日志奖励
            self.career = data.rewardTb.career
        end
        if(self.career==nil)then self.career={0} end

        if data.rewardTb and data.rewardTb.recharge1 then -- 充值超过X钻时奖励1
            self.recharge1 = data.rewardTb.recharge1
        end
        if(self.recharge1==nil)then self.recharge1={0} end

        if data.rewardTb and data.rewardTb.recharge2 then -- 充值超过X钻时奖励2
            self.recharge2 = data.rewardTb.recharge2
        end
        if(self.recharge2==nil)then self.recharge2={0} end

        if data.rewardTb and data.rewardTb.callbackGet then -- 召回奖励
            self.callbackGet = data.rewardTb.callbackGet
        end
        if(self.callbackGet==nil)then self.callbackGet={0} end

        if data.rewardTb and data.rewardTb.callrechargeGet then -- 回归玩家充值达到指定额度给召回玩家的奖励
            self.callrechargeGet = data.rewardTb.callrechargeGet
        end
        if(self.callrechargeGet==nil)then self.callrechargeGet={0} end

        if data.rewardTb and data.rewardTb.gift then --应援奖励
            self.gift = data.rewardTb.gift
        end
        if(self.gift==nil)then self.gift={0} end

        if data.rewardTb and data.rewardTb.fbreward then -- 分享奖励
            self.fbreward = data.rewardTb.fbreward
        end
        if(self.fbreward==nil)then self.fbreward={0} end

        if data.rewardTb and data.rewardTb.returnGet then -- 回归玩家奖励
            self.returnGet = data.rewardTb.returnGet
        end
        if(self.returnGet==nil)then self.returnGet={0} end
        -----------------玩家数据
        if data.lx then -- 连续充值次数
            self.lx = data.lx
        end
        if(self.lx==nil)then self.lx=0 end

        if data.gem then -- 累计充值钻石
            self.gem = data.gem
        end
        if(self.gem==nil)then self.gem=0 end

        if data.lt then -- 上次充值时间
            self.lt = data.lt
        end
        if(self.lt==nil)then self.lt=0 end

        if data.gn then -- 累计充值可领取次数
            self.gn = data.gn
        end
        if(self.gn==nil)then self.gn=0 end

        if data.sn then -- 累计充值可领取次数
            self.sn = data.sn
        end
        if(self.sn==nil)then self.sn=0 end

        if data.careerinfo  then --航海日志     注册时间/加入军团时间&军团名/军功/好友数/游戏时长
            self.careerinfo = data.careerinfo
        end
        if(self.careerinfo==nil)then self.careerinfo={0} end

        if data.cr  then --航海日志领取记录 0未领取 1已领取
            self.cr = data.cr
        end
        if(self.cr==nil)then self.cr={0} end

        if data.score then -- 全服应援积分
            self.score = data.score
        end
        if(self.score==nil)then self.score=0 end

        if data.support  then --全服应援奖励状态 0未领取 1已领取
            self.support = data.support
        end
        if(self.support==nil)then self.support={0} end

        if data.anv_a1 then -- 蓝卡
            self.anv_a1 = data.anv_a1
        end
        if(self.anv_a1==nil)then self.anv_a1=0 end

        if data.anv_a2 then -- 红卡
            self.anv_a2 = data.anv_a2
        end
        if(self.anv_a2==nil)then self.anv_a2=0 end

        if data.anv_b1 then -- 卡碎片1
            self.anv_b1 = data.anv_b1
        end
        if(self.anv_b1==nil)then self.anv_b1=0 end
        
        if data.anv_b2 then -- 卡碎片2
            self.anv_b2 = data.anv_b2
        end
        if(self.anv_b2==nil)then self.anv_b2=0 end
        
        if data.anv_b3 then -- 卡碎片3
            self.anv_b3 = data.anv_b3
        end
        if(self.anv_b3==nil)then self.anv_b3=0 end
        
        if data.anv_b4 then -- 卡碎片4
            self.anv_b4 = data.anv_b4
        end
        if(self.anv_b4==nil)then self.anv_b4=0 end

        if data.returncharge then
            self.returncharge=data.returncharge
        end
        if data.ic then
            self.ic=data.ic
        end
        if data.bd then
            self.bd=data.bd
        end
        if data.u then
            self.u=data.u
        end
        if data.sn then
            self.sn=data.sn
        end
        if data.gn then
            self.gn=data.gn
        end
        if data.gem then
            self.gem=data.gem
        end
        if data.lx then
            self.lx=data.lx
        end
        if data.rechargeNum then
            self.rechargeNum=data.rechargeNum
        end
        if data.lxr then
            self.lxr=data.lxr
        end
        if data.lt then
            self.lt=data.lt
        end
        if data.callbackGetLimit then
            self.callbackGetLimit=data.callbackGetLimit
        end
        if data.bn then
            self.bn=data.bn
        end
        if data.callrechargeGetLimit then
            self.callrechargeGetLimit=data.callrechargeGetLimit
        end
        if data.rcn then
            self.rcn=data.rcn
        end
        if data.returnRecharge then
            self.returnRecharge=data.returnRecharge
        end
        if data.rewardTb and data.rewardTb.rechargeGet then
            self.rechargeGet = data.rewardTb.rechargeGet
        end
    end
end

function acAnniversary2Vo:resetData()
    self.v = 0
end