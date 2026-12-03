acZqjlInfoPanel = smallDialog:new()
function acZqjlInfoPanel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = G_getLS(500, 600)

    return nc
end


function acZqjlInfoPanel:dispose()
    self.thisW = nil
    self.thisH = nil
end

function acZqjlInfoPanel:init(layerNum)
    
    self.layerNum = layerNum

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("acZqjlBkg.png", CCRect(270, 140, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("hcgc_main_info_title"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    -- titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-22,self.thisH-G_getH(closeBtnItem)-8))
    self.bgLayer:addChild(self.closeBtn)
    
    self:initTableView(item, cfg, callBack)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), closeFun)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function acZqjlInfoPanel:initTableView()
    local descLb=G_addWrapLb(self.bgLayer, ccp(10, self.thisH-80), getlocal("acZqjl_main_info"), G_getLS(20,16), self.thisW-20, {anchorCcp=ccp(0,1), lbType="center", fColor=ccc3(0,0,0)})

    local iconBkg = G_addScale9Sp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-160), "acZqjlCellBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(524, 220), {anchorCcp=ccp(0.5, 1), childNum=0})
    local titleBkg=G_addScale9Sp(iconBkg, ccp(0, G_getH(iconBkg)), "acZqjlCellTitleBkg.png", CCRect(9, 9, 2, 2), CCSizeMake(524, 35), {anchorCcp=ccp(0, 1)})
    G_addWrapLb(titleBkg, G_getC(titleBkg), getlocal("hcgc_main_info_limit"), 22, G_getW(titleBkg)-20, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    
    local acCfg=acZqjlVoApi:getAcVo().acCfg
    local cfgTb=FormatItem(acCfg.limitList, true, true)
    local len=math.ceil(#cfgTb/5)
    self.tvH=len*120
    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.thisW, self.thisH-280),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,100))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(10)

    local function closeFun()
        self:close()
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5,35), getlocal("confirm"), "newUI_btn5.png", "newUI_btn5.png", closeFun, {touchNum=5, anchorCcp=ccp(0.5,0)})

end

function acZqjlInfoPanel:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.thisW,self.tvH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local itemW=80
        local acCfg=acZqjlVoApi:getAcVo().acCfg
        local cfgTb=FormatItem(acCfg.limitList, true, true)
        local len=math.ceil(#cfgTb/5)
        for i=1,len do
            for j=1,5 do
                local sx=20+(j-1)*(itemW+20)+itemW*0.5
                local sy=self.tvH-(itemW+35)*i

                local idx=(i-1)*5+j
                local item=cfgTb[idx]

                if item then
                    local useNum=acZqjlVoApi:getLimitItemNum(item.key)
                    local icon=G_addItem(cell, self.layerNum, ccp(sx, sy), itemW, item, {anchorCcp=ccp(0.5,0), touchNum=2})
                    local color= useNum>=item.num and G_ColorRed or ccc3(35, 173, 51)
                    G_addLb(cell, ccp(sx, sy-5), math.max((item.num-useNum), 0).."/"..item.num, 20, {anchorCcp=ccp(0.5,1), fColor=color})
                end
            end
        end

        return cell

    elseif fn=="ccTouchBegan" then
           self.isMoved=false
           return true
    elseif fn=="ccTouchMoved" then
           self.isMoved=true
    elseif fn=="ccTouchEnded"  then
           
    elseif fn=="ccScrollEnable" then
        -- if newGuidMgr:isNewGuiding()==true then
        --     return 0
        -- else
            return 1
        -- end
    end
end

