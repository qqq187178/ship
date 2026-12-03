acRewardTaskVo=activityVo:new()
function acRewardTaskVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	self.maxRN=0
	self.curSJ=0
	self.curRN=0
	self.allN=0
	self.version=1
	return nc
end

function acRewardTaskVo:updateSpecialData(data)
    if data~=nil then
    	if data.cfg then
    		require "luascript/script/config/gameconfig/xuanshangtaskCfg"
    		self.version=data.cfg
    		local cfg = xuanshangtaskCfg["cfg"..self.version]
    		self.maxRN=cfg.refreshNum
			self.allN=cfg.extraReward
			self.taskList=cfg.taskList
			self.shopList=cfg.shopList
    	end
        if data.refreshNum then
            self.maxRN=data.refreshNum
        end
        if data.xsgold then
            self.curSJ=data.xsgold
        end
        if data.rn then
            self.curRN=data.rn
        end
        if data.extraReward then
            self.allN=data.extraReward
        end
        if data.tk then
        	self.taskTb={}
        	for k,v in pairs(data.tk) do
                if v.s==3 then
                    v.sortIdx=1000
                elseif v.s==1 then
                    v.sortIdx=100
                else
                    v.sortIdx=1
                end
        		table.insert(self.taskTb,v)
        	end
            local function sortFunc(a,b)
                if a and b and a.sortIdx and b.sortIdx then
                    return a.sortIdx<b.sortIdx
                end 
            end
            table.sort(self.taskTb,sortFunc)
        end
        if data.shop then
        	self.shopData = {}
        	for k,v in pairs(data.shop) do
        		local shopInfo=self.shopList[v.index]
        		shopInfo.n=v.n
        		shopInfo.index=v.index
                shopInfo.sortIdx=v.index
        		table.insert(self.shopData, shopInfo)
        	end
        	local function sortFunc(a,b)
                if a and b and a.index and b.index then
                	return a.index<b.index
                end 
            end
            table.sort(self.shopData,sortFunc)

            for k,v in pairs(self.shopData) do
                if v.n<v.limit and self.curSJ>=v.price then
                    v.sortIdx=v.index
                else
                    v.sortIdx=v.index+100
                end 
            end

            local function sortFunc2(a,b)
                if a and b and a.sortIdx<b.sortIdx then
                	return true
                end 
            end
            table.sort(self.shopData,sortFunc2)
        end
    end
end