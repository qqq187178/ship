acAllianceshareVo=activityVo:new()
function acAllianceshareVo:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    self.list={}
    self.drawInfoTb={}
    self.drawNumTb={}
	return nc
end

function acAllianceshareVo:updateSpecialData(data)
    if data~=nil then
        if data.rewardTB then
            self.infoTb=data.rewardTB
        end
        if data.charge then
        	self.drawNumTb=data.charge
        end
        if data.list then
            self.list=data.list
            local function sortFunc(a,b)
                if a and b and a[8]>b[8] then
                    return true
                end
            end
            table.sort(self.list,sortFunc)
        end
        if data.ginfo and data.ginfo.ulist then
            self.drawInfoTb[data.ginfo.id]=data.ginfo
        end

    end
end