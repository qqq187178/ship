heroMinisterDHDialog = smallDialog:new()
function heroMinisterDHDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 550

    return nc
end

function heroMinisterDHDialog:init(layerNum, vo, callBack)
    
    self.layerNum = layerNum
    self.vo=vo
    self.callBack=callBack

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("heroMiniSter_lb8"), 22)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 22)
    -- titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=0})

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-3)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-12,self.bgSize.height-10))
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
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
function heroMinisterDHDialog:initTableView()
    local vo=self.vo
    local quality=ministerCfg.mFragmentList[vo.fid].quality
    local spId=quality==2 and "p3" or "p4"
    local curNum=heroMinisterVoApi:getBagNum(vo.fid)
    local maxNum=ministerCfg.ministerStarList[vo.starNum+1].needFNums
    local needNum=maxNum-curNum
    local wnNum=heroMinisterVoApi:getBagNum(spId) --万能碎片
    local dhMaxNum=math.min(wnNum, needNum)

    -- icon
    local rd={}
    rd.minister={}
    rd.minister[1]={}
    rd.minister[1][spId]=1
    local item1=FormatItem(rd, true, true)[1]
    -- local item1=FormatItem({minister={{(quality==2 and "p3" or "p4")=1,index=1}}}, true, true)[1]
    G_addItem(self.bgLayer, self.layerNum+1, ccp(self.thisW*0.25, self.thisH-135), 110, item1, {anchorCcp=ccp(0.5,0.5), touchNum=5, isHideInfoPanelNum=true})
    
    G_addSp(self.bgLayer, ccp(self.thisW*0.5,self.thisH-135), "minister_arrow3.png", {anchorCcp=ccp(0.5,0.5)})

    local rd={}
    rd.minister={}
    rd.minister[1]={}
    rd.minister[1][vo.fid]=1
    local item2=FormatItem(rd, true, true)[1]
    G_addItem(self.bgLayer, self.layerNum+1, ccp(self.thisW*0.75, self.thisH-135), 110, item2, {anchorCcp=ccp(0.5,0.5), touchNum=5})

    -- slider
    self:initSlider(dhMaxNum)

    -- btn
    local function autoFun(a,b,tag)
        print(a,b,tag)
        if self.callBack then
            self.callBack()
        end
        self:close()
        if self.callBack then
            self.callBack(-1)
        end
    end
    local exBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.7,30), getlocal("heroMiniSter_lb11"), "newUI_btn4.png", "newUI_btn4.png", autoFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
    G_addLb(self.bgLayer, ccp(self.thisW*G_getLS(0.7,0.4), 90), getlocal("heroMiniSter_lb35",{needNum}), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
    if dhMaxNum<needNum then
        exBtn:setEnabled(false)
    end

    local function sureFun()
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)
                
                if self.callBack then
                    self.callBack(self.costNum)
                end
                self:close()

                local tipStr=getlocal("heroMiniSter_lb65", {self.costNum, item2.name})
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tipStr,28,nil,nil)
            end
        end
        socketHelper:minister_exchange(vo.fid, self.costNum, getDataback)
    end
    local function dhFun( ... )
        local dhNum=self.costNum
        local nameStr=getlocal(self.vo.name)
        local tipstr=getlocal("heroMiniSter_lb37",{dhNum, item1.name, item2.name})
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),tipstr,nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.3,30), getlocal("heroMiniSter_lb8"), "newUI_btn5.png", "newUI_btn5.png", dhFun, {touchNum=5, anchorCcp=ccp(0.5,0)})

end

function heroMinisterDHDialog:initSlider(maxNum)
    G_addScale9Sp(self.bgLayer, ccp(10,260), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(self.thisW-20, 120), {anchorCcp=ccp(0,1), childNum=0} )

    local minNum=1
    local function changeLb(value)
        self.costNum=value
        if self.costLb then
            self.costLb:setString(FormatNumber(value).."/"..FormatNumber(maxNum))
        end
    end
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        changeLb(count)
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png");
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(minNum);
    slider:setMaximumValue( maxNum );
    slider:setValue(minNum);
    slider:setPosition(self.thisW*0.5,220)
    self.bgLayer:addChild(slider,2)

    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
      
    local function touchMinus()
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5-30,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+10,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local bgSp = CCSprite:createWithSpriteFrameName("newUI_numBkg.png");
    bgSp:setAnchorPoint(ccp(0.5,0));
    bgSp:setPosition(self.thisW*0.5,dy-55);
    self.bgLayer:addChild(bgSp);

    local costLb = GetTTFLabel(FormatNumber(minNum).."/"..FormatNumber(maxNum), 25)
    costLb:setAnchorPoint(ccp(0.5, 0.5))
    bgSp:addChild(costLb)
    costLb:setPosition(G_getC(bgSp))
    self.costLb=costLb
end

function heroMinisterDHDialog:dispose()

    self.thisW = nil
    self.thisH = nil
    
end
