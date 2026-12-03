acWsjkhThrowDialog=newSmallDialog:new()

function acWsjkhThrowDialog:new(idx,callFunction)
    local nc={}
    setmetatable(nc,self)
    self.__index= self

    nc.idx = idx
    nc.callFunction = callFunction
    nc.iconNum = 4

    return nc
end

function acWsjkhThrowDialog:disposeOther() 

end

function acWsjkhThrowDialog:initContent()
    local vo=acWsjkhVoApi:getAcVo()
    self.rewardTb = FormatItem(vo.pool[self.idx],true,true)
    self.len = SizeOfTable(self.rewardTb)
    self.cellH=math.ceil(self.len/self.iconNum)*110+60
    local btnY = 60

    local function throwHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        
        if self.callFunction then
            local function cfun()
                self:close()
            end
            self.callFunction(tag==1 and 1 or vo.itemNumTb[self.idx],cfun)
        end
        -- self:close()
    end

    local goBtn=GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",throwHandler,1,getlocal("ac_wsjkh_tab2_lab6"),25)
    goBtn:setAnchorPoint(ccp(0.5,0.5))
    local goMenu=CCMenu:createWithItem(goBtn);
    goMenu:setTouchPriority(-(self.layerNum-1)*20-7);
    goMenu:setPosition(ccp(self.dialogWidth/2-100,btnY))
    self.bgLayer:addChild(goMenu)

    local drawBtn=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",throwHandler,2,getlocal("ac_wsjkh_tab2_btn2"),25)
    drawBtn:setAnchorPoint(ccp(0.5,0.5))
    local drawMenu=CCMenu:createWithItem(drawBtn);
    drawMenu:setTouchPriority(-(self.layerNum-1)*20-7);
    drawMenu:setPosition(ccp(self.dialogWidth/2+100,btnY))
    self.bgLayer:addChild(drawMenu)

    if vo.itemNumTb[self.idx]<1 then
        goBtn:setEnabled(false)
        drawBtn:setEnabled(false)
    end



    local descLbY = self.dialogHeight - 57
    local str11="ac_wsjkh_tab2_lab7"
    if vo.appear and vo.appear==2 then
        str11="ac_wsjkh2_tab2_lab7"
    end

    local descLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth*0.5, descLbY), getlocal(str11), G_getLS(22,16), self.dialogWidth-20, {lbType="center", anchorCcp=ccp(0.5, 1)})

    local tvBgY = 110
    local tvBgH=descLb:getPositionY()-G_getH(descLb)-10-tvBgY
    local tvBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, tvBgY), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.dialogWidth-15, tvBgH), {anchorCcp=ccp(0.5,0), childNum=1})
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.dialogWidth,tvBgH - 20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0, tvBgY+10))
    self.tv:setMaxDisToBottomOrTop(60)
    self.bgLayer:addChild(self.tv,2)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvBgH+tvBgY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvBgY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})

end

function acWsjkhThrowDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize=CCSizeMake(self.dialogWidth, self.cellH)
    return tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local vo=acWsjkhVoApi:getAcVo()
    local iconW = 80
    local iconInterval = 30

    for i=1,self.len do
        local function callFun()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            end
            return false
        end
        
        local idx=(i-1)%self.iconNum
        local sx=(self.dialogWidth-self.iconNum*(iconW+iconInterval)+iconInterval)/2 + iconW/2 + idx*(iconW+iconInterval)
        local sy=self.cellH-30-110*math.floor((i-1)/self.iconNum)
        local middlePic = G_addItem(cell, self.layerNum, ccp(sx, sy), iconW, self.rewardTb[i], {anchorCcp = ccp(0.5, 1),isShowNum=true, touchNum=3, showFdj=true})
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

function acWsjkhThrowDialog:dispose()
end


