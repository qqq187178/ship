acDeminingVo = activityVo:new()

function acDeminingVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.totalCount=0
    self.count=0
    self.p_count=0
    self.support=0
    self.wheelnum=0
    return nc
end

function acDeminingVo:updateSpecialData(data)
	if data.taskList then
		self.taskList=data.taskList
	end
    if data.showList1 then
        self.showList1=data.showList1
    end
    if data.showList2 then
        self.showList2=data.showList2
    end
    if data.showList3 then
        self.showList3=data.showList3
    end
    if data.flash1 then
        self.flash1=data.flash1
    end
    if data.flash2 then
        self.flash2=data.flash2
    end
    if data.flash3 then
        self.flash3=data.flash3
    end
    if data.cost1 then
        self.cost1=data.cost1
    end
    if data.cost2 then
        self.cost2=data.cost2
    end
    if data.cell then
        self.cell=data.cell
    end
    if data.randPart then
        self.randPart=data.randPart
    end
    if data.status then
        self.status=data.status
    end
    if data.partName then
        self.partNameTb=data.partName
    end
    if data.partCell then
        self.partCellTb=data.partCell
    end
    if data.totalCount then
        self.totalCount=data.totalCount
    end
    if data.count then
        self.count=data.count
    end
    if data.p_count then
        self.p_count=data.p_count
    end
    if data.support then
        self.support=data.support
    end
    if data.wheelnum then
        self.wheelnum=data.wheelnum
    end
    if data.showRate then
        self.showRate=data.showRate
    end
    if data.task then
        self.task=data.task
    end
end