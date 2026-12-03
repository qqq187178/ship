acGhostVo = activityVo:new()

function acGhostVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.count=0
    return nc
end

function acGhostVo:updateSpecialData(data)
	if data.taskList then
		self.taskList=data.taskList
	end
    if data.cost1 then
        self.cost1=data.cost1
    end
    if data.support then
        self.support=data.support
    end
    if data.cell then
        self.cellTb=data.cell
        if self.showTb==nil then
            self.showTb=self:randomCell(data.cell)
        end
    end
    if data.status then
        self.status=data.status
        if self.status==0 then
            self.cellTb=nil
            self.showTb=nil
        end
    end
    if data.showRate then
        self.showRate=data.showRate
    end
    if data.position then
        self.chouTb=data.position
    end
    if data.count then
        self.count=data.count
    end
    if data.task then
        self.task=data.task
    end
    if data.ghostItem then
        self.ghostItem=data.ghostItem
    end
end

function acGhostVo:randomCell(cell)
    local len=SizeOfTable(cell)
    local showTb={}
    local len2=len
    for i=1,len do
        local idx=math.random(1,len2)
        local rd=table.remove(cell,idx)
        if SizeOfTable(rd)>0 then
            table.insert(showTb,rd)
        end
        len2=len2-1
    end
    return showTb
end