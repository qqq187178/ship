acWwyfVo=activityVo:new()
function acWwyfVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acWwyfVo:updateSpecialData(data)
    if data~=nil then

        if data.cfg then 
            self.version = data.cfg
        end
        
        if data.levelLimit then 
            self.levelLimit = data.levelLimit
        end

        if data.rewardTb and data.rewardTb.careerList then 
            self.careerList = data.rewardTb.careerList
        end

        if data.rewardTb and data.rewardTb.giftList then 
            self.giftList = data.rewardTb.giftList
        end
        
        if data.rewardTb and data.rewardTb.fbreward then 
            self.fbreward = data.rewardTb.fbreward
        end
        ----------------------------------------------
        if data.ca then --- 生涯数据 注册时间/加入军团时间和军团名/军功/好友/累计时长
            self.ca = data.ca
        end

        if data.c then --- 生涯奖励领取记录
            self.c = data.c
        end

        if data.zgFlag then --- 特别礼包购买记录
            self.zgFlag = data.zgFlag
        end
    end
end

function acWwyfVo:resetData()
    self.v = 0
end