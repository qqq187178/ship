acSqhxDialog=commonDialog:new()

function acSqhxDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acSqhxDialog:show()
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        base:cancleWait()

        -- show的动画完成后，需要执行的代码
        if self and self.showCompleted then
            self:showCompleted()
        end
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function acSqhxDialog:showDialog(layerNum)
    local openDialog=acSqhxDialog:new()
    local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("ac_sqhx_title"),true,layerNum);
    sceneGame:addChild(vd,layerNum)
end

function acSqhxDialog:initTableView()
    local vo=acSqhxVoApi:getAcVo()
    local cfg=vo.acCfg
    self.bkgW=580+40
    self.bkgH=690+125

    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg)

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnniversary3_big_bg.png",CCRect(304, 80, 1, 1),function()end)
    bkg:setContentSize(CCSizeMake(self.bkgW,self.bkgH))
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5-20))
    self.bgLayer:addChild(bkg)

    local sp=G_addSp_noPlist(bkg, "public/acSqhxBkg.jpg", ccp(self.bkgW*0.5, 10), {anchorCcp=ccp(0.5,0)})
    sp:setScale(1.05)

    local function gotoFun()
        G_closeAllCommonDialog()
        mainUI:changeToMainLand()
        local moveX = G_VisibleSizeWidth-portScene.sceneSp:boundingBox().size.width
        local moveY = 9999
        local posTb=portScene:checkBound(ccp(moveX,moveY))
        local moveTo = CCMoveTo:create(0.8, posTb)
        if portScene.clayer ~= nil then
            portScene.clayer:runAction(moveTo)
        end
    end
    G_addBtn(bkg, self.layerNum, ccp(self.bkgW*0.5, 30), getlocal("ac_lighttower_tab1_btn2"), "ac_common_btn3.png", "ac_common_btn4.png", gotoFun, {touchNum=5, anchorCcp=ccp(0.5,0)})

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")

    local tlb = GetTTFLabel(getlocal("ac_sqhx_title"),G_getLS(G_mainTitleSize,20))
    tlb:setAnchorPoint(ccp(0.5,1))
    tlb:setPosition(ccp(self.bkgW*0.5,self.bkgH-15))
    bkg:addChild(tlb)

    local function cfun()
        self:close()
    end
    local cBtnItem=GetButtonItem("acAnniversary3_exit1.png","acAnniversary3_exit2.png","acAnniversary3_exit2.png",cfun)
    cBtnItem:setAnchorPoint(ccp(1,1))
    local cBtn = CCMenu:createWithItem(cBtnItem)
    cBtn:setPosition(self.bkgW-35,self.bkgH-5)
    cBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    bkg:addChild(cBtn,2)


    ---------
    local titleW = self.bkgW-20
    local titleH = 60
    local vo = acSqhxVoApi:getAcVo()
    local backSprie = G_addScale9Sp(bkg, ccp(self.bkgW*0.5, self.bkgH-70), "ac_common_infoBkg1.png", CCRect(10,10,1,1), CCSizeMake(titleW, titleH), {anchorCcp=ccp(0.5,1)} )
    
    G_addAcTime(backSprie, vo.st, vo.et, ccp(20,titleH*0.5), {type=3})
    G_addInfoBtn(backSprie, self.layerNum, ccp(titleW-50, titleH*0.5), 3, "ac_sqhx_info", {scale=0.8, paramTb={{acSqhxVoApi:getShowTime()},{},{}}})

    local xx,lbv=G_addLabelView(bkg, self.layerNum, ccp(25, self.bkgH-260), CCSizeMake(titleW-20,120), getlocal("ac_sqhx_desc2",{acSqhxVoApi:getShowTime()}))
    lbv:setColor(G_ColorYellow)
    

    return self.bgLayer
end


function acSqhxDialog:update()
    
end


function acSqhxDialog:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end




