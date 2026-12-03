shipFormationGemTipsSD=newSmallDialog:new()

function shipFormationGemTipsSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 425
	return nc
end

function shipFormationGemTipsSD:initOtherParams()
    self.gidTa = shipFormationVoApi:getGidTa()
end

--sf_gem_tips_f1 sf_gem_tips_f2
function shipFormationGemTipsSD:initContent()

    local bg1 = G_addSp(self.bgLayer,ccp(self.dialogWidth / 2,self.dialogHeight - 46),"sf_gem_tips_f1.png",{anchorCcp = ccp(0.5,1)})
    local bg2 = G_addSp(self.bgLayer,ccp(self.dialogWidth / 2,self.dialogHeight - 141),"sf_gem_tips_f2.png",{anchorCcp = ccp(0.5,1)})

    G_addWrapLb(self.bgLayer,ccp(self.dialogWidth / 2,self.dialogHeight - 78),getlocal("ship_formation_gem_tips_text"),G_getLS(20,18),self.dialogWidth - 70, {fColor = ccc3(249,169,98),anchorCcp=ccp(0.5,1), lbType="center"})

    --如果小于3个直接展示 大于3个滑动
    if SizeOfTable(self.gidTa) <= 3 then
        self:showGemList()
    else
        local function callBack(...)
            return self:eventHandler1(...)
        end
        local hd1= LuaEventHandler:createHandler(callBack)
        self.tv1=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(430, 100),nil)
        self.tv1:setPosition(ccp(47,32))
        -- self.tv1:setMaxDisToBottomOrTop(80)
        self.tv1:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        bg2:addChild(self.tv1,1)
    end

     --激活 or 镶嵌宝石
    local function clickBtn()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        shipFormationVoApi:resetGidTa()
        self:close()
    end

    local btn = G_addBtn(self.bgLayer,self.layerNum,ccp(self.dialogWidth / 2,27),getlocal("confirm"),"newUI_btn5.png","newUI_btn5.png",clickBtn,{anchorCcp = ccp(0.5,0)})
end

function shipFormationGemTipsSD:showGemList()
    local itemW1 = 100
    local midW1 = 44
   
    local num  = SizeOfTable(self.gidTa)
    local width = num * itemW1 + ((num - 1) * midW1)
    local posXTb = G_getIconSequencePosx(2,itemW1 + midW1,self.dialogWidth / 2,num)
    for k,v in pairs(self.gidTa) do
        local data = shipFormationVoApi:getGemData(v)
        if data then
            local gdata = G_clone(data)
            gdata[5] = "g999"
            local p,proSp = shipFormationVoApi:createGemIcon(gdata,self.bgLayer,ccp(posXTb[k],self.dialogHeight - 220),{noTouch = true,layerNum = self.layerNum})
            proSp:setPercentage(0)
        end
    end
end

function shipFormationGemTipsSD:eventHandler1(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.gidTa) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(131,100)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellData = self.gidTa[idx + 1]
        if cellData then
            local data = shipFormationVoApi:getGemData(cellData)
            if data then
                local gdata = G_clone(data)
                gdata[5] = "g999"
                local p,proSp = shipFormationVoApi:createGemIcon(gdata,cell,ccp(50,50),{noTouch = true,layerNum = self.layerNum})
                proSp:setPercentage(0)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

function shipFormationGemTipsSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end



