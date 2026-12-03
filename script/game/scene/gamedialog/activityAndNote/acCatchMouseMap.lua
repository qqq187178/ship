acCatchMouseMap = {}

function acCatchMouseMap:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acCatchMouseMap:fastTick()
    if self.mouseSpTb then
        for k,v in pairs(self.mouseSpTb) do
            v:run()
        end
	end
end

function acCatchMouseMap:isOver()
    local allTb=self.mouseSpTb or {}
    local isAllRun=SizeOfTable(allTb)==self.allNum
    local isAllDie=true
    if allTb and isAllRun then
        for k,v in pairs(allTb) do
            if v.isDie==false then
                isAllDie=false
            end
        end
        return isAllDie
    end
    return false
end

function acCatchMouseMap:init(mapSp,layerNum,callFun)
    local vo=acCatchMouseVoApi:getAcVo()
    self.taPosTb=vo.taPosTb
    self.mapSp=mapSp
    self.updataTaFun=callFun

	self:initTa(mapSp,layerNum)
    if acCatchMouseVoApi.zhiYinV then
        self:showZhiYin(mapSp)
    end

    local vo=acCatchMouseVoApi:getAcVo()
    local bkgStr="public/acCatchMouse_map2.png"
    if vo.version==2 then
        bkgStr="public/acCatchMouse_map2_v2.png"
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local backSprie =CCSprite:create(bkgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprie:setAnchorPoint(ccp(0.5,0.5))
    backSprie:setPosition(ccp(self.mapSp:getContentSize().width*0.5,self.mapSp:getContentSize().height*0.5))
    self.mapSp:addChild(backSprie,8)
end

function acCatchMouseMap:resetTaSelect()
    acCatchMouseVoApi.taVTb={true,false,false,false,false}
    local taVTb=acCatchMouseVoApi.taVTb
    for k,v in pairs(self.taTb) do
        local isShow=taVTb[k]
        local sp1=tolua.cast(self.taTb[k]:getChildByTag("111"),"CCSprite")
        local sp2=tolua.cast(self.taTb[k]:getChildByTag("222"),"CCSprite")
        sp1:setVisible(isShow)
        sp2:setVisible(isShow)
        if isShow==true then
            self.taTb[k]:setColor(ccc3(255,255,255))
        else
            self.taTb[k]:setColor(G_ColorGray)
        end
    end
    self.updataTaFun({1})
end

function acCatchMouseMap:fight(fightData,mapSp)
    self.allNum=SizeOfTable(fightData)
    self:showArror()
    self.mouseSpTb={}
    self.mouseSpTb2={}
    for k,v in pairs(fightData) do
        local mouseSp=acCatchMouseSp:new()
        local function attFun(idx,endP)
            self:showAttEff(idx,endP)
        end
        local mmSp=mouseSp:init(v,mapSp,attFun)

        local function callFun ()
            self.mouseSpTb[k] = mouseSp
        end
        local delay = CCDelayTime:create(v.delay)
        local sArr = CCArray:create()
        local  sfun=CCCallFuncN:create(callFun)
        sArr:addObject(delay)
        sArr:addObject(sfun)
        local fseq = CCSequence:create(sArr)
        mmSp:runAction(fseq)
        self.mouseSpTb2[k] = mmSp
    end
end

function acCatchMouseMap:showAttEff(idx,endP)
    local stP=self.taPosTb[idx]
    local taSp=CCSprite:createWithSpriteFrameName("acCM_ta4.png")
    taSp:setAnchorPoint(ccp(0.5,0.5))
    taSp:setPosition(ccp(stP.x,stP.y))
    self.mapSp:addChild(taSp,9)

    local function callFun ()
        taSp:removeFromParentAndCleanup(true)
        taSp=nil
    end
    local  sfun=CCCallFuncN:create(callFun)
    local mvTo=CCMoveTo:create(0.1,endP)
    local acArr=CCArray:create()
    acArr:addObject(mvTo)
    acArr:addObject(sfun)
    local seq = CCSequence:create(acArr)
    taSp:runAction(seq)
end

function acCatchMouseMap:initTa(mapSp,layerNum)
    self.taTb={}
    for k,v in pairs(self.taPosTb) do
        local function clkHandler()
            acCatchMouseVoApi.zhiYinV=false
            if self.zhiyinSp then
                self.zhiyinSp:stopAllActions()
                self.zhiyinSp:removeFromParentAndCleanup(true)
                self.zhiyinSp=nil
            end
            local isFree=acCatchMouseVoApi:isFree()
            if isFree==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_catchmouse_tab1_free_tips"),25)
                do return end
            end

            local sp1=tolua.cast(self.taTb[k]:getChildByTag("111"),"CCSprite")
            local sp2=tolua.cast(self.taTb[k]:getChildByTag("222"),"CCSprite")
            sp1:setVisible(not sp1:isVisible())
            sp2:setVisible(not sp2:isVisible())
            if sp1:isVisible()==true then
                self.taTb[k]:setColor(ccc3(255,255,255))
            else
                self.taTb[k]:setColor(G_ColorGray)
            end

            local taIdxTb={}
            for k,v in pairs(self.taTb) do
                local taSp=tolua.cast(v:getChildByTag("111"),"CCSprite")
                if taSp:isVisible()==true then
                    table.insert(taIdxTb,k)
                    acCatchMouseVoApi.taVTb[k]=true
                else
                    acCatchMouseVoApi.taVTb[k]=false
                end
            end
            self.updataTaFun(taIdxTb)
        end
        local btnSp1=CCSprite:createWithSpriteFrameName("acCM_ta1.png")
        local btnSp2=CCSprite:createWithSpriteFrameName("acCM_ta1.png")
        local btnSp3=CCSprite:createWithSpriteFrameName("acCM_ta1.png")
        local taSp1=CCMenuItemSprite:create(btnSp1, btnSp2, btnSp3)
        taSp1:setRotation(v.r)
        local taBtn = CCMenu:createWithItem(taSp1)
        taBtn:setTouchPriority(-(layerNum-1)*20-3)
        taBtn:setAnchorPoint(ccp(0.5,0.5))
        taBtn:setPosition(ccp(v.x,v.y))
        mapSp:addChild(taBtn,10)

        local taSp2=CCSprite:createWithSpriteFrameName("acCM_ta2.png")
        taSp2:setAnchorPoint(ccp(0.5,0.5))
        taSp2:setPosition(ccp(taSp1:getContentSize().width*0.5,taSp1:getContentSize().height*0.5))
        taSp1:addChild(taSp2)
        taSp2:setVisible(false)
        taSp2:setTag(111)

        local taSp3=CCSprite:createWithSpriteFrameName("acCM_ta3.png")
        taSp3:setAnchorPoint(ccp(0.5,0.5))
        taSp3:setPosition(ccp(taSp2:getPositionX(),taSp2:getPositionY()))
        taSp1:addChild(taSp3)
        taSp3:setVisible(false)
        taSp3:setTag(222)

        local vo=acCatchMouseVoApi:getAcVo()
        local bkgStr="acCM_ta5.png"
        if vo.version==2 then
            bkgStr="acCM_ta5_v2.png"
        end
        local fwSp=CCSprite:createWithSpriteFrameName(bkgStr)
        fwSp:setAnchorPoint(ccp(1,0.9))
        fwSp:setPosition(ccp(taSp1:getContentSize().width*0.5,taSp1:getContentSize().height*0.5))
        taSp1:addChild(fwSp)
        fwSp:setTag(333)

        local rotate = CCRotateBy:create(5,360)
        local repeatForever1 = CCRepeatForever:create(rotate)
        local reverseBy1 = rotate:reverse()
        local repeatForever2 = CCRepeatForever:create(reverseBy1)

        taSp2:runAction(repeatForever1)
        taSp3:runAction(repeatForever2)

        local isV=acCatchMouseVoApi.taVTb[k]
        if isV then
            taSp2:setVisible(true)
            taSp3:setVisible(true)
            taSp1:setColor(ccc3(255,255,255))
        else
            taSp1:setColor(G_ColorGray)
        end
        if k~=1 then
            taSp1:registerScriptTapHandler(clkHandler)
        end
        self.taTb[k]=taSp1
    end
    local taIdxTb={}
    for k,v in pairs(acCatchMouseVoApi.taVTb) do
        if v==true then
            table.insert(taIdxTb,k)
        end
    end
    self.updataTaFun(taIdxTb)
end

function acCatchMouseMap:showArror()
    self.mvTb={}
    for i=1,3 do
        self.mvTb[i]={}
        local sp1=CCSprite:createWithSpriteFrameName("acCM_arrow.png")
        sp1:setPosition(20+(i-1)*10,235)
        self.mapSp:addChild(sp1,12)
        sp1:setOpacity(50)
        self.mvTb[i]=sp1
        if i == 1 then
            sp1:setOpacity(255)
        else
            sp1:setOpacity(50)
        end
    end
    self.actionSp=0
    local function onActionEnd()
        self.actionSp=self.actionSp + 1
        if(self.actionSp>3)then
            self.actionSp=1
        end

        local fadeOut=CCFadeTo:create(0.2,50)
        local delay=CCDelayTime:create(0.2)
        local callFunc=CCCallFunc:create(onActionEnd)
        local fadeIn=CCFadeTo:create(0.2,255)
        local acArr=CCArray:create()
        acArr:addObject(fadeIn)
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        acArr:addObject(fadeOut)
        local seq=CCSequence:create(acArr)

        if self.mvTb and self.mvTb[self.actionSp] then
            self.mvTb[self.actionSp]:runAction(seq)
        end
    end
    onActionEnd()
end

function acCatchMouseMap:dispose()
    if self.mouseSpTb2 then 
        for k,v in pairs(self.mouseSpTb2) do
            print(k,v,SizeOfTable(self.mouseSpTb2),99999)
            v:stopAllActions()
            if self.mouseSpTb[k] then
                self.mouseSpTb[k]:die()
            end
            v:removeFromParentAndCleanup(true)
            v=nil
        end
    end
    self.mouseSpTb2={}

    if self.mvTb then
        for k,v in pairs(self.mvTb) do
            v:stopAllActions()
            v:removeFromParentAndCleanup(true)
            v=nil
        end
    end
    self.mvTb=nil
    -- for k,v in pairs(self.taTb) do
    --     local sp1=tolua.cast(v:getChildByTag("111"),"CCSprite")
    --     local sp2=tolua.cast(v:getChildByTag("222"),"CCSprite")
    --     sp1:stopAllActions()
    --     sp1:removeFromParentAndCleanup(true)
    --     sp1=nil
    --     sp2:stopAllActions()
    --     sp2:removeFromParentAndCleanup(true)
    --     sp2=nil
    --     v:stopAllActions()
    --     v:removeFromParentAndCleanup(true)
    --     v=nil
    -- end

end


function acCatchMouseMap:showZhiYin(mapSp)
    local arrow=CCSprite:createWithSpriteFrameName("GuideArow.png")
    local aimPos= ccp(self.taPosTb[2].x,self.taPosTb[1].y+arrow:getContentSize().height*0.4)
    local arrowPos= ccp(aimPos.x,aimPos.y-50)

    arrow:setAnchorPoint(ccp(0.5,0.5))
    arrow:setPosition(aimPos)
    arrow:setScale(0.6)
    mapSp:addChild(arrow,12)
    

    local function showArrowAction()
        local mvTo=CCMoveTo:create(0.35,aimPos)
        local mvBack=CCMoveTo:create(0.35,arrowPos)
        local seq=CCSequence:createWithTwoActions(mvTo,mvBack)
        arrow:runAction(CCRepeatForever:create(seq))
    end
    local fadeIn=CCFadeIn:create(0.3)
    local ffunc=CCCallFuncN:create(showArrowAction)
    local fseq=CCSequence:createWithTwoActions(fadeIn,ffunc)
    arrow:runAction(fseq)
    self.zhiyinSp=arrow
end