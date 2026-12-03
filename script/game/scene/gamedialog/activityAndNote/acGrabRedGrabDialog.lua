acGrabRedGrabDialog={

}
function acGrabRedGrabDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum=nil
    self.dialogLayer=nil
    self.bgLayer=nil
    self.closeBtn=nil
    self.normalHeight=170
    self.recodeBg = nil

    spriteController:addPlist("public/acGrabRed/acGrabRed.plist")
    spriteController:addTexture("public/acGrabRed/acGrabRed.pvr.ccz")

    spriteController:addPlist("public/acGrabRed/acGrabRedEff.plist")
    spriteController:addTexture("public/acGrabRed/acGrabRedEff.pvr.ccz")

    return nc
end

function acGrabRedGrabDialog:init(layerNum,redid)
    self.layerNum=layerNum

    local function getArmsRaceRecode(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then            
            if sData and sData.data then
                acGrabRedVoApi:updateLog(sData.data)
                self:initLayer(layerNum)
                self:grabRed()
            end
        end
    end
    
    socketHelper:getRedInformation(redid,getArmsRaceRecode)

end

function acGrabRedGrabDialog:grabRed()
    local function onGrab(tag,object)
        local grabOver = acGrabRedVoApi:checkIfGrabOver() -- 红包是否已经抢完了
        local sharer = acGrabRedVoApi:getGrabSharer()
        local grabed = false
        local redid = 0
        if sharer ~= nil and SizeOfTable(sharer) == 2 then
            redid = sharer[1]
            grabed = acGrabRedVoApi:checkIfGrabedByRedid(redid) -- 我是否抢到了该红包
        end

        if grabOver == true or grabed == true then
            -- PlayEffect(audioCfg.mouseClick)
            -- self:close()
        else
            local function grabCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    local flag = sData.data.flag
                    local flagTip = nil
                    if flag == 1 then -- 红包抢夺成功
                        flagTip = getlocal("activity_grabRed_grabSuccess")
                    elseif flag == 2 then --已经领取过
                        flagTip = getlocal("activity_grabRed_grabed")
                    elseif flag == 3 then -- 红包不存在
                        flagTip = getlocal("activity_grabRed_redNotExist")
                    elseif flag == 4 then -- 红包派发完了
                        flagTip = getlocal("activity_grabRed_grabOver")
                    end


                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),flagTip,30)
                    acGrabRedVoApi:updateLog(sData.data)
                    local redid = 0
                    if sharer ~= nil and SizeOfTable(sharer) == 2 then
                        redid = sharer[1]
                    end
                    acGrabRedVoApi:updateGrabed(redid)
                    -- 抢到的代币
                    if sData.data.subgems and sData.data.subgems > 0 then
                        acGrabRedVoApi:addCurrentPoint(sData.data.subgems)
                    end
                    self:update()
                end
            end
            if redid > 0 then
                socketHelper:grabRed(redid,grabCallback)
            end
        end
    end
    onGrab()
end

function acGrabRedGrabDialog:initLayer(layerNum)
 
    base:setWait()
    if G_isIphone5() == true or G_isIphoneX() == true then
        self.normalHeight=220
    end
    isfullScreen=true

    local size=CCSizeMake(640,G_VisibleSize.height)

    self.isTouch=false
    self.isUseAmi=true
    if layerNum then
        self.layerNum=layerNum
    else
        self.layerNum=4
    end
    local rect=size
     
    local function touchHander()

    end
   
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(G_getPanelBgPicName("panelBg.png"),G_getPanelBgRect(CCRect(168, 86, 10, 10)),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(size)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    
    local btnPic1, btnPic2 = G_getCloseBtnPicName("closeBtn.png","closeBtn_Down.png")

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem(btnPic1,btnPic2,btnPic2,close,nil,nil,nil);
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))

    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(rect.width-closeBtnItem:getContentSize().width,rect.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)

    local titleLb
    if G_getCurChoseLanguage() == "de" or G_getCurChoseLanguage() == "en" or G_getCurChoseLanguage() =="in" or G_getCurChoseLanguage() =="thai" or G_getCurChoseLanguage() =="ru" or G_getCurChoseLanguage() =="pt" then
        titleLb = GetTTFLabelWrap(getlocal("activity_grabRed_title"),33,CCSizeMake(dialogBg:getContentSize().width-220,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter);
    else
        titleLb= GetTTFLabel(getlocal("activity_grabRed_title"),40)
    end

    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(dialogBg:getContentSize().width/2, dialogBg:getContentSize().height-40))
    dialogBg:addChild(titleLb)


    local function touchLuaSpr()

    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelBg.png",CCRect(168, 86, 10, 10),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,960)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg,1)

    self.bgLayer:setPosition(getCenterPoint(sceneGame))
    self:initContent()
    -- self.bgLayer:setPosition(CCPointMake(G_VisibleSize.width/2,-self.bgLayer:getContentSize().height))
    sceneGame:addChild(self.bgLayer,self.layerNum)

    self:show()

    --return self.bgLayer
end


--设置对话框里的tableView
function acGrabRedGrabDialog:initContent()
    local fontSize = G_getLS(20, 18)
    local shareBeginX = 35

    -- 底下的背景
    local contentBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-80), "ac_grabRed_contentBkg.jpg", CCRect(320,990,1,1), CCSizeMake(G_SW, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
    local parentH = G_getH(contentBg)
    local parentW = G_getW(contentBg)
    self.contentBg = contentBg

    -- 背景上的动画
    local effSp = G_addOneEff(contentBg, ccp(G_getW(contentBg)/2, G_getH(contentBg) - 320), 8, "ac_grabRed_contentBkg_eff_",{delay=0.125, isblend=false, anchorCcp=ccp(0.5, 0.5)})
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)

    -- base:addNeedRefresh(self)

    local sharer = acGrabRedVoApi:getGrabSharer()
    if sharer ~= nil and SizeOfTable(sharer) == 2 then
        -- 分享人
        local sharerLb = G_addLb(contentBg, ccp(shareBeginX, parentH - 60), getlocal("activity_grabRed_sharer",{sharer[2]}), fontSize, {fColor=ccc3(239, 221, 137), anchorCcp=ccp(0, 1), childNum = 1})

        -- 分享人消息
        local desc = getlocal("activity_grabRed_shareDesc",{sharer[2]})
        local chestDesc = G_addLabelView(contentBg, self.layerNum, ccp(shareBeginX, G_getH(contentBg) - 195), CCSizeMake(320, 90), desc, {fontsize=fontSize, lbType="left",fColor=ccc3(255,255,255), childNum=1, verticalTextAlignment=kCCVerticalTextAlignmentTop})
    end

    self:update()
    
end

function acGrabRedGrabDialog:showNoRecodeTitle()
    local noRecode = GetTTFLabel(getlocal("activity_grabRed_noGraber"), 25)
    noRecode:setAnchorPoint(ccp(0.5,1))
    noRecode:setPosition(ccp(G_getW(self.recodeBg)/2, G_getH(self.recodeBg)/2))
    self.recodeBg:addChild(noRecode)
end


function acGrabRedGrabDialog:update()
    if self.recodeBg ~= nil then
        self.recodeBg:removeFromParentAndCleanup(true)
    end
    local parentH = G_getH(self.contentBg)
    local parentW = G_getW(self.contentBg)
    local fontSize = G_getLS(20, 18)

    local function bgClick(hd,fn,idx)
    end
    self.recodeBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),bgClick)
    self.recodeBg:setContentSize(CCSizeMake(G_SW - 70, 225))
    self.recodeBg:setAnchorPoint(ccp(0.5,1))
    self.recodeBg:setPosition(ccp(G_SW/2, parentH - 420))
    self.recodeBg:setTouchPriority(0)
    self.recodeBg:setOpacity(0)
    self.contentBg:addChild(self.recodeBg)

    -- 领取记录标题
    local grabTitle = G_addLb(self.recodeBg, ccp(G_getW(self.recodeBg)/2, G_getH(self.recodeBg)), getlocal("activity_grabRed_grabRecodeTitle"), G_getLS(24, 20), {fColor=ccc3(239, 221, 137), anchorCcp=ccp(0.5, 1), childNum = 1})

    local vo = acGrabRedVoApi:getAcVo()
    local isStart = false
    if vo ~= nil then
        isStart = activityVoApi:isStart(vo)
    end

    local recodes = acGrabRedVoApi:getGrabRecode()
    local grabOver = acGrabRedVoApi:checkIfGrabOver() -- 红包是否已经抢完了
    local sharer = acGrabRedVoApi:getGrabSharer()
    local grabed = false
    if sharer ~= nil and SizeOfTable(sharer) == 2 then
        grabed = acGrabRedVoApi:checkIfGrabedByRedid(sharer[1]) -- 我是否抢到了该红包
    end
    local tip = nil
    if recodes ~= nil then
        local len = SizeOfTable(recodes)
        if len > 0 then
            local index = 0
            local singeH = 50
            local totoalH = G_getH(self.recodeBg) - 40
            for k,v in pairs(recodes) do
                if v ~= nil then
                    -- 单条记录
                    local recode = G_addLb(self.recodeBg, ccp(50, totoalH - index * singeH), getlocal("activity_grabRed_grabRecode",{v[1], v[2]}), fontSize, {anchorCcp=ccp(0, 1), childNum = 1})

                    index = index + 1
                end
            end
            if isStart == false then
            elseif grabOver == true then
                tip = getlocal("activity_grabRed_grabOver")
            elseif grabed == true then
                tip = getlocal("activity_grabRed_grabSuccess")
            end
        else   
            self:showNoRecodeTitle()
        end
    else
        self:showNoRecodeTitle()
    end
    if isStart == false then
        tip = getlocal("activity_grabRed_redNotExist")
    end

    if tip ~= nil then
        -- 按钮上的一行提示
        local grabOverLb = G_addLb(self.recodeBg, ccp(G_getW(self.recodeBg)/2, -90), tip, 25, {fColor=G_ColorRed, anchorCcp=ccp(0.5, 0), childNum = 1})
    end

    local function onGrab(tag,object)
        local grabOver = acGrabRedVoApi:checkIfGrabOver() -- 红包是否已经抢完了
        local sharer = acGrabRedVoApi:getGrabSharer()
        local grabed = false
        local redid = 0
        if sharer ~= nil and SizeOfTable(sharer) == 2 then
            redid = sharer[1]
            grabed = acGrabRedVoApi:checkIfGrabedByRedid(redid) -- 我是否抢到了该红包
        end

        if grabOver == true or grabed == true then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        else
            local function grabCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    local flag = sData.data.flag
                    local flagTip = nil
                    if flag == 1 then -- 红包抢夺成功
                        flagTip = getlocal("activity_grabRed_grabSuccess")
                    elseif flag == 2 then --已经领取过
                        flagTip = getlocal("activity_grabRed_grabed")
                    elseif flag == 3 then -- 红包不存在
                        flagTip = getlocal("activity_grabRed_redNotExist")
                    elseif flag == 4 then -- 红包派发完了
                        flagTip = getlocal("activity_grabRed_grabOver")
                    end


                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),flagTip,30)
                    acGrabRedVoApi:updateLog(sData.data)
                    local redid = 0
                    if sharer ~= nil and SizeOfTable(sharer) == 2 then
                        redid = sharer[1]
                    end
                    acGrabRedVoApi:updateGrabed(redid)
                    -- 抢到的代币
                    if sData.data.subgems and sData.data.subgems > 0 then
                        acGrabRedVoApi:addCurrentPoint(sData.data.subgems)
                    end
                    self:update()
                end
            end
            if redid > 0 then
                socketHelper:grabRed(redid,grabCallback)
            end
        end
    end
    
    local btnStr
    local textSize=25
    if grabOver == true or grabed == true then
        btnStr = getlocal("ok")
    else
        if G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="ru" then
            textSize=20
        end
        btnStr = getlocal("activity_grabRed_grab")
    end

    -- 按钮
    local grabItem=GetButtonItem("ac_common_btn3.png","ac_common_btn4.png","ac_common_btn4.png",onGrab,nil,btnStr,G_getLS(22, 18))
    grabItem:setAnchorPoint(ccp(0.5, 1))
    local grabBtn=CCMenu:createWithItem(grabItem)
    grabBtn:setAnchorPoint(ccp(0.5,0.5))
    grabBtn:setPosition(ccp(G_getW(self.recodeBg)/2, G_is5x(-200, -150)))
    grabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.recodeBg:addChild(grabBtn)
end


function acGrabRedGrabDialog:tick()

end
function acGrabRedGrabDialog:close()

    if hasAnim==nil then
        hasAnim=true
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog-1
    for k,v in pairs(base.commonDialogOpened_WeakTb) do
         if v==self then
             v=nil
             base.commonDialogOpened_WeakTb[k]=nil
         end
    end
    if base.allShowedCommonDialog<0 then
        base.allShowedCommonDialog=0
    end
    local function realClose()
        return self:realClose()
    end
    if base.allShowedCommonDialog==0 and storyScene.isShowed==false then
        if portScene.clayer~=nil then
            if sceneController.curIndex==0 then
                portScene:setShow()
            elseif sceneController.curIndex==1 then
                mainLandScene:setShow()
            elseif sceneController.curIndex==2 then
                worldScene:setShow()
            end
            mainUI:setShow()
        end
    end
   -- base:removeFromNeedRefresh(self) --停止刷新
   local fc= CCCallFunc:create(realClose)
   local moveTo=CCMoveTo:create((hasAnim==true and 0.3 or 0),CCPointMake(G_VisibleSize.width/2,-self.bgLayer:getContentSize().height))
   local acArr=CCArray:create()
   acArr:addObject(moveTo)
   acArr:addObject(fc)
   local seq=CCSequence:create(acArr)
   self.bgLayer:runAction(seq)

end
function acGrabRedGrabDialog:realClose()

    self.bgLayer:removeFromParentAndCleanup(true)
    self:dispose()

end
--显示面板,加效果
function acGrabRedGrabDialog:show()
   local moveTo=CCMoveTo:create(0.3,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
   local function callBack()
        if portScene.clayer~=nil then
            if sceneController.curIndex==0 then
                portScene:setHide()
            elseif sceneController.curIndex==1 then
                mainLandScene:setHide()
            elseif sceneController.curIndex==2 then
                worldScene:setHide()
            end
            
          
            mainUI:setHide()
            --self:getDataByType() --只有Email使用这个方法
        end
       base:cancleWait()
   end
   base.allShowedCommonDialog=base.allShowedCommonDialog+1
   table.insert(base.commonDialogOpened_WeakTb,self)
   local callFunc=CCCallFunc:create(callBack)
   local seq=CCSequence:createWithTwoActions(moveTo,callFunc)
   self.bgLayer:runAction(seq)
end
function acGrabRedGrabDialog:dispose()
    spriteController:removePlist("public/acGrabRed/acGrabRed.plist")
    spriteController:removeTexture("public/acGrabRed/acGrabRed.pvr.ccz")

    spriteController:removePlist("public/acGrabRed/acGrabRedEff.plist")
    spriteController:removeTexture("public/acGrabRed/acGrabRedEff.pvr.ccz")

    self.layerNum=nil
    self.dialogLayer=nil
    self.bgLayer=nil
    self.closeBtn=nil
    self.normalHeight=nil
    -- base:removeFromNeedRefresh(self) --停止刷新
    self.recodeBg = nil
    self=nil
end
