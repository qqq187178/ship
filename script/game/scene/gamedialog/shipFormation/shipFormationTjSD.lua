shipFormationTjSD=newSmallDialog:new()

function shipFormationTjSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 872
    self.bkg = "newUI_bkg26.png"
    self.closeBtnPic = "newUI_closeBtn4.png"
    self.selectArr = {}
    self.selectIndex = nil
    self.bgRect = CCRect(268, 50, 1, 1)
	return nc
end

function shipFormationTjSD:initOtherParams(params)
    self.pointId = params.pointId
    self.shipId = params.shipId
    self.planId = params.planId
end

function shipFormationTjSD:initContent()

    self.rtList = shipFormationVoApi:getRtList(self.shipId)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(540,726),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,89))
    self.bgLayer:addChild(self.tv,1)

    local function clickBtn()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.selectIndex then
            local function callback()
                eventDispatcher:dispatchEvent("shipFormation.ChangeGem",{type = "useForamtion"})
                G_showTipsDialog(getlocal("tender_prop_used_ok"))
                self:close()
            end
            shipFormationVoApi:shipFormationUseformation(self.shipId,self.planId,self.selectIndex,callback)
        else
            G_showTipsDialog(getlocal("ship_formation_use_tips"))
        end
    end
    --更换按钮
    local btn3 = G_addBtn(self.bgLayer,self.layerNum,ccp(self.dialogWidth / 2,25),getlocal("use"),"newUI_btn5.png","newUI_btn5.png",clickBtn,{anchorCcp = ccp(0.5,0)})
end

function shipFormationTjSD:eventHandler(handler,fn,idx,cel)
    local width = 540
    local height = 240
    local size = CCSizeMake(width,height)
    if fn=="numberOfCellsInTableView" then
        if(next(self.rtList)==nil)then
            return 0
        end
        return #self.rtList
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick(t1,t2,tag)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==true then
                do return end
            end
            if self.selectIndex == tag then
                return
            end
            self.selectIndex = tag
            self:updateSel()
        end
        local cellNode
        local index = idx + 1
        local cellData = self.rtList[index]
        if cellData then
            local bg = G_addSp(cell,ccp(width / 2,height / 2),"ship_fm_tjzx_f.png",{anchorCcp = ccp(0.5,0.5)})
            local floor = G_addSp(bg,ccp(width / 2,height / 2),"ship_fm_tjzx_type" .. self.shipId .. "_" .. index .. ".png",{anchorCcp = ccp(0.5,0.5)})
            local name = G_addWrapLb(bg,ccp(width - 38,height  - 18),getlocal("ship_fm_tj_ship" .. self.shipId .. "_title" .. index),G_getLS(22,18),510, {anchorCcp=ccp(1,0.5), lbType="right", childNum=1})
            local desc = G_addWrapLb(bg,ccp(width - 29,height  - 72),getlocal("ship_fm_tj_ship" .. self.shipId .. "_text" .. index),G_getLS(18,16),510, {anchorCcp=ccp(1,0.5), lbType="right", childNum=1})
            local tjxq = G_addWrapLb(bg,ccp(width - 29,height  - 164),getlocal("ship_fm_tj_gem"),G_getLS(18,16),510, {anchorCcp=ccp(1,0.5), lbType="right", childNum=1})
            local attr = G_addWrapLb(bg,ccp(width - 29,height  - 198),getlocal("ship_fm_tj_ship" .. self.shipId .. "_gem" .. index),G_getLS(18,16),300, {fColor = ccc3(32,234,132),anchorCcp=ccp(1,0.5), lbType="right", childNum=1})
            local sel = G_addSp(bg,getCenterPoint(bg),"ship_fm_tjzx_s.png",{tag = index,layerNum = self.layerNum,callFun = cellClick,opacity = 0,anchorCcp = ccp(0.5,0.5)})

            cellNode = {sel = sel,floor = floor,name = name,desc = desc,tjxq = tjxq,attr = attr}
            self.selectArr[index] = sel
            self:updateCell(cellNode,index)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function shipFormationTjSD:updateSel()
    for key, value in pairs(self.selectArr) do
        value:setOpacity(key == self.selectIndex and 255 or 0)
    end
end

function shipFormationTjSD:updateCell()
   
end

function shipFormationTjSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end





