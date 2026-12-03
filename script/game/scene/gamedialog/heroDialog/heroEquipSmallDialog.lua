-- 显示将领装备强化道具跳转面板,challangeList渠道列表，rtype:跳转面板的类型
function smallDialog:showHeroEquipPropJumpDialog(item,curNum,needNum,challangeList,rtype,layerNum,successCallBack)
      local sd=smallDialog:new()
      local dialog=sd:initHeroEquipPropJumpDialog(item,curNum,needNum,challangeList,rtype,layerNum,successCallBack)
      return sd
end
function smallDialog:initHeroEquipPropJumpDialog(item,curNum,needNum,challangeList,rtype,layerNum,successCallBack)
    self.layerNum=layerNum
    self.isTouch=true
    self.isUseAmi=true
    local function touchHandler()
    
    end
    bgSrc = "newUI_bkg2.png"
    size = CCSizeMake(524, 550)
    inRect = CCRect(266, 60, 1, 1)
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHandler)
    self.dialogLayer=CCLayer:create()
    
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    local function touchDialog()
      
    end

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()
    
    local titleLb = GetTTFLabel(getlocal("ac_ann6_toget_title"),22)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(size.width/2,size.height-26))
    dialogBg:addChild(titleLb)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(size.width-closeBtnItem:getContentSize().width-12,size.height-closeBtnItem:getContentSize().height-12))
    dialogBg:addChild(self.closeBtn)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local LbY = 530
    -- 道具信息
    local icon = G_getItemIcon(item,100,true,layerNum)
    icon:ignoreAnchorPointForPosition(false)
    icon:setAnchorPoint(ccp(0.5,1))
    icon:setPosition(ccp(100,self.bgSize.height-70))
    icon:setIsSallow(false)
    icon:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(icon,1)


    local propNameLb=GetTTFLabelWrap(item.name,G_t5,CCSize(300, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    propNameLb:setPosition(icon:getPositionX()+icon:getContentSize().width+10,self.bgSize.height-85)
    propNameLb:setAnchorPoint(ccp(0,1));
    self.bgLayer:addChild(propNameLb)

    local propNumLb = GetTTFLabelWrap(getlocal("propOwned")..curNum.."/"..needNum,G_t5,CCSize(300, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    propNumLb:setAnchorPoint(ccp(0,1))
    propNumLb:setPosition(ccp(icon:getPositionX()+icon:getContentSize().width+10,propNameLb:getPositionY()-propNameLb:getContentSize().height-20))
    self.bgLayer:addChild(propNumLb)

    if rtype == 100 then    --舰队编制特殊处理
        propNumLb:setString(getlocal("shipformation_get_prop_num",{curNum}))
    end
    
    local isMoved=false
    local cellWidth=size.width-20
    local cellHeight=130
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            -- return SizeOfTable(heroEquipVoApi:getPropChannelList(item.id))
            return #challangeList
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local function cellClick( ... )
                
            end
            local titleStr = ""
            local subDescStr = ""
            local isUnlock=false
            local pointId = challangeList[idx+1]
            local chapterId,index=heroEquipChallengeVoApi:getChapterIdByPointId(pointId)
            if rtype==1 then
                
                titleStr = getlocal("equip_explore_title")
                subDescStr = heroEquipChallengeVoApi:getLocalPointName(chapterId,index)
                isUnlock=heroEquipChallengeVoApi:checkPointIsUnlock(chapterId,index)
            elseif rtype==2 then
                titleStr = getlocal("equip_lab_title")
                subDescStr = getlocal("get_prop_channel_Desc1",{item.name})
                isUnlock=true  
            elseif rtype==3 then
                titleStr = getlocal("equip_lab_title")
                subDescStr = getlocal("get_prop_channel_Desc1",{item.name})
                isUnlock=true   
            elseif rtype==4 then
                titleStr = getlocal("activity_timelimit_open")
                subDescStr = getlocal("activity_seikoStoneShop_title")
                local seikoShopVo = activityVoApi:getActivityVo("seikoStoneShop")
                if seikoShopVo ~= nil and activityVoApi:isStart(seikoShopVo) == true then
                    local canGetByAc = acSeikoStoneShopVoApi:checkIfCanBuy(item.id)
                    if canGetByAc == true then
                        isUnlock=true
                    end
                end
                if isUnlock == false then
                --限时精工石商店还没有，等做了这个活动再改成上面的逻辑
                    titleStr = getlocal("prop_followUpActivityOutput")
                    subDescStr = getlocal("alliance_notOpen")
                end
            elseif rtype==99 then
                titleStr = getlocal("prop_noOpen")
                subDescStr = getlocal("alliance_notOpen")
                isUnlock=false     
            elseif rtype==100 then      --舰队编制道具产出
                --当 rtype 为100时 needNum当作编制的跳转类型来使用
                titleStr = getlocal("shipformation_get_prop_title" ..needNum)
                subDescStr = getlocal("shipformation_get_prop_desc",{titleStr,item.name})
                isUnlock=true       
            end
            local function clickEquipHandler( ... )
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
                if self.refreshData.tableView and self.refreshData.tableView:getScrollEnable()==true and self.refreshData.tableView:getIsScrolled()==true then
                    return
                end
                if isUnlock==false then
                    return
                end
                self:close()
                if rtype==1 then
                    --请求打开装备探索页面
                    heroEquipChallengeVoApi:openSpecifiedPointDialog(chapterId,index,self.layerNum + 1,successCallBack)
                elseif rtype==2 then
                    heroEquipVoApi:openEquipLabDialog(self.layerNum+1,true,successCallBack)
                elseif rtype==3 then
                    heroEquipVoApi:openEquipLabDialog(self.layerNum+1,false,successCallBack)
                elseif rtype==4 and acSeikoStoneShopVoApi then
                    local isEnable,level = acSeikoStoneShopVoApi:isCanJoinActivity()
                    if isEnable == false then
                        --弹出等级不足的提示
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_newyearseve_lvllack",{level}),30)
                    else
                        acSeikoStoneShopVoApi:openSeikoStoneShopDialog(self.layerNum+1)
                    end  
                elseif rtype==100 then
                    successCallBack(needNum)
                end
            end


            local backSprie=G_addScale9Sp(cell, ccp(10,0), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(cellWidth,cellHeight-2), {anchorCcp=ccp(0,0), chilNum=1} )
            local mBkg2=G_addSp(backSprie, ccp(G_getW(backSprie)*0.5, G_getH(backSprie)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1)})
            local nameLb=G_addLb(mBkg2, ccp(G_getW(mBkg2)*0.5, G_getH(mBkg2)*0.5), titleStr, G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

            local subDescLb=GetTTFLabelWrap(subDescStr,G_t5,CCSize(G_getW(backSprie)-120, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            subDescLb:setPosition(ccp(10,G_getH(backSprie)*0.4))
            subDescLb:setAnchorPoint(ccp(0,0.5));
            backSprie:addChild(subDescLb)
            
            
            local addH = 0
            if G_getCurChoseLanguage() ~="cn" and G_getCurChoseLanguage() ~="tw"then
                addH = -20
            end
            if isUnlock==true then
                local equipBtn=GetButtonItem("newUI_goto.png","newUI_goto.png","newUI_goto.png",clickEquipHandler,11,nil,0)
                local equipMenu=CCMenu:createWithItem(equipBtn)
                equipMenu:setAnchorPoint(ccp(0.5,0.5))
                equipMenu:setPosition(backSprie:getContentSize().width-50,G_getH(backSprie)*0.4)
                equipMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                backSprie:addChild(equipMenu,1)
            else
                local unlockStr="local_war_stage_1"
                if rtype==4 then
                    unlockStr="backstage1985"
                end
                local lockLb=GetTTFLabel(getlocal(unlockStr),G_t5)
                lockLb:setPosition(ccp(backSprie:getContentSize().width-25,backSprie:getContentSize().height/2+addH))
                lockLb:setAnchorPoint(ccp(1,0.5));
                backSprie:addChild(lockLb)
                lockLb:setColor(G_ColorRed)
            end
            

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    
    local tvH=G_getPy(icon)-100-20-25
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.refreshData.tableView=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(size.width-10, tvH),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-5)
    self.refreshData.tableView:setAnchorPoint(ccp(0,0))
    self.refreshData.tableView:setPosition(0,25)
    self.bgLayer:addChild(self.refreshData.tableView,2)

    self:addForbidSp(self.bgLayer,size,layerNum)

    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end



-- 进阶成功面板
-- hid英雄id,eid当前装备id，nextEid下个等级的装备id,titleStr标题，,productOrder英雄品阶,isAdvance--是否是进阶
function smallDialog:showHeroEquipUpgradeDialog(hid,eid,productOrder,titleStr,layerNum,callBack,isAdvance)
      local sd=smallDialog:new()
      local dialog=sd:initHeroEquipUpgradeDialog(hid,eid,productOrder,titleStr,layerNum,callBack,isAdvance)
      return sd
end
function smallDialog:initHeroEquipUpgradeDialog(hid,eid,productOrder,titleStr,layerNum,callBack,isAdvance)
    self.layerNum=layerNum
    self.isTouch=true
    self.isUseAmi=true
    local function touchHandler()
        
    end
    self.dialogLayer=CCLayer:create()
    local dialogBg = G_addSp_noPlist(self.dialogLayer, "public/hero/hero_equip_upgrade_bkg.png", ccp(G_SW*0.5, G_SH*0.5+80), {anchorCcp=ccp(0.5,0.5), childNum=2})
    self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)

    local size=CCSizeMake(560,760)
    self.bgSize=size
    -- self.bgLayer:setContentSize(size)
    self:show()

    -- self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    -- self.dialogLayer:addChild(self.bgLayer,2);
    -- self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(220)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,-1)

    local titleLb=GetTTFLabelWrap(titleStr,G_getLS(30,25),CCSize(self.bgLayer:getContentSize().width-40, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-330))
    titleLb:setAnchorPoint(ccp(0.5,1));
    self.bgLayer:addChild(titleLb,3)
    -- titleLb:setColor(G_ColorYellowPro)
    local lineY = titleLb:getPositionY()-titleLb:getContentSize().height+5

    local function clickIconHandler( ... )
        
    end
    local iconSize = CCSizeMake(100,100)
    local equipIconSp1 = nil
    if isAdvance ~= nil and isAdvance == true then
        equipIconSp1 = heroEquipVoApi:getEquipIcon(hid,iconSize,eid,clickIconHandler,nil,productOrder,nil,-1)
    else
        equipIconSp1 = heroEquipVoApi:getEquipIcon(hid,iconSize,eid,clickIconHandler,-1,productOrder)
    end  
    equipIconSp1:setAnchorPoint(ccp(0.5,1))
    equipIconSp1:setPosition(ccp(150,lineY-30))
    self.bgLayer:addChild(equipIconSp1)

    local equipIconSp2 = heroEquipVoApi:getEquipIcon(hid,iconSize,eid,clickIconHandler,nil,productOrder)    
    equipIconSp2:setAnchorPoint(ccp(0.5,1))
    equipIconSp2:setPosition(ccp(self.bgLayer:getContentSize().width-150,lineY-30))
    self.bgLayer:addChild(equipIconSp2)

    -- local arowSp=CCSprite:createWithSpriteFrameName("GuideArow.png")
    -- arowSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,lineSp1:getPositionY()-30-equipIconSp2:getContentSize().height/2))
    -- self.bgLayer:addChild(arowSp)
    -- arowSp:setRotation(-90)

    local posY = lineY-30-equipIconSp2:getContentSize().height/2

    local upSignSp = CCSprite:createWithSpriteFrameName("hero_equip_upgrade_arrow3.png")
    upSignSp:setFlipY(true)
    upSignSp:setAnchorPoint(ccp(0.5,1))
    upSignSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,posY+60))
    self.bgLayer:addChild(upSignSp)

    local bottomSignSp = CCSprite:createWithSpriteFrameName("hero_equip_upgrade_arrow3.png")
    bottomSignSp:setAnchorPoint(ccp(0.5,0))
    bottomSignSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,posY-60))
    self.bgLayer:addChild(bottomSignSp)
    local mvTb={}
    local startX=self.bgLayer:getContentSize().width/2 - 30
    
    for i=1,3 do
        mvTb[i]={}
        local sp1=CCSprite:createWithSpriteFrameName("hero_equip_upgrade_arrow1.png")
        sp1:setPosition(startX + (i - 1)*30,posY)
        self.bgLayer:addChild(sp1)
        mvTb[i][1]=sp1
        local sp2=CCSprite:createWithSpriteFrameName("hero_equip_upgrade_arrow2.png")
        sp2:setOpacity(0)
        sp2:setPosition(startX + (i - 1)*30,posY)
        self.bgLayer:addChild(sp2)
        mvTb[i][2]=sp2
    end
    local actionSp=0
    local function onActionEnd()
        actionSp=actionSp + 1
        if(actionSp>3)then
            actionSp=1
        end
        local fadeOut=CCFadeOut:create(0.5)
        local delay=CCDelayTime:create(0.5)
        local callFunc=CCCallFunc:create(onActionEnd)
        local fadeIn=CCFadeIn:create(0.5)
        local acArr2=CCArray:create()
        acArr2:addObject(fadeIn)
        acArr2:addObject(delay)
        acArr2:addObject(fadeOut)
        local seq2=CCSequence:create(acArr2)
        mvTb[actionSp][2]:runAction(seq2)
        local acArr=CCArray:create()
        acArr:addObject(fadeOut)
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        acArr:addObject(fadeIn)
        local seq=CCSequence:create(acArr)
        mvTb[actionSp][1]:runAction(seq)
    end
    onActionEnd()

    local equipNameStr = nil
    if isAdvance and isAdvance == true then
        equipNameStr = heroEquipVoApi:getEquipName(hid,eid,nil)
    else
        equipNameStr = heroEquipVoApi:getEquipName(hid,eid,-1)
    end

    local equipNameLb1=GetTTFLabel(equipNameStr,G_t5)
    equipNameLb1:setPosition(equipIconSp1:getPositionX(),equipIconSp1:getPositionY()-equipIconSp1:getContentSize().height)
    equipNameLb1:setAnchorPoint(ccp(0.5,1));
    self.bgLayer:addChild(equipNameLb1)
    -- equipNameLb1:setColor(G_ColorYellowPro)

    local equipNameLb2=GetTTFLabel(heroEquipVoApi:getEquipName(hid,eid,nil),G_t5)
    equipNameLb2:setPosition(equipIconSp2:getPositionX(),equipIconSp2:getPositionY()-equipIconSp2:getContentSize().height)
    equipNameLb2:setAnchorPoint(ccp(0.5,1));
    self.bgLayer:addChild(equipNameLb2)
    -- equipNameLb2:setColor(G_ColorYellowPro)

    local lineY2 = equipNameLb2:getPositionY()-equipNameLb2:getContentSize().height-10
    G_addScale9Sp(self.bgLayer, ccp(0, lineY2-5), "hero_equip_upgrade_desc_bkg.png", CCRect(320, 10, 1, 1), CCSizeMake(563, 80), {anchorCcp=ccp(0,1), childNum=0})

    -- local lineSp2 = CCSprite:createWithSpriteFrameName("LineCross.png");
    -- lineSp2:setAnchorPoint(ccp(0.5,0.5));
    -- lineSp2:setPosition(self.bgLayer:getContentSize().width/2,equipNameLb2:getPositionY()-equipNameLb2:getContentSize().height-25)
    -- self.bgLayer:addChild(lineSp2,2)
    -- lineSp2:setScaleX((self.bgLayer:getContentSize().width-30)/lineSp2:getContentSize().width)

    local attList1 = nil
    if isAdvance and isAdvance == true then
        attList1=heroEquipVoApi:getAttList(hid,eid,nil,productOrder,nil,-1)
    else
        attList1=heroEquipVoApi:getAttList(hid,eid,-1,productOrder)
    end
    local titleBgY = 0
    if attList1 and SizeOfTable(attList1)>0 then
        local index = 0
        for k,v in pairs(attList1) do
            local equipAttrNameLb1=GetTTFLabel(v["lb"][1]..":",G_t5)
            local py1 = lineY2-(equipNameLb1:getContentSize().height+5)*index-30
            equipAttrNameLb1:setAnchorPoint(ccp(1,0.5));
            self.bgLayer:addChild(equipAttrNameLb1)
            local propertyStr = "+"..v.value
            -- if k~="first" then
            if v["key"]~="first" then    
                propertyStr = "+"..(v.value).."%"
            end
            local equipAttrNumLb1=GetTTFLabel(propertyStr,G_t5)
            equipAttrNumLb1:setAnchorPoint(ccp(0,0.5));
            self.bgLayer:addChild(equipAttrNumLb1)
            index=index+1
            local temW = equipAttrNameLb1:getContentSize().width-equipAttrNumLb1:getContentSize().width
            equipAttrNameLb1:setPosition(ccp(equipIconSp1:getPositionX()+temW/2,py1))
            equipAttrNumLb1:setPosition(ccp(equipIconSp1:getPositionX()+temW/2,py1))
            titleBgY=py1-equipAttrNameLb1:getContentSize().height-8
        end
    end

    local attList2=heroEquipVoApi:getAttList(hid,eid,nil,productOrder)
    if attList2 and SizeOfTable(attList2)>0 then
        local index = 0
        for k,v in pairs(attList2) do
            local equipAttrNameLb2=GetTTFLabel(v["lb"][1]..":",G_t5)
            local py1 = lineY2-(equipNameLb2:getContentSize().height+5)*index-30
            equipAttrNameLb2:setAnchorPoint(ccp(1,0.5))
            self.bgLayer:addChild(equipAttrNameLb2)
            local propertyStr = "+"..v.value
            -- if k~="first" then
            if v["key"]~="first" then    
                propertyStr = "+"..(v.value).."%"
            end
            local equipAttrNumLb2=GetTTFLabel(propertyStr,G_t5)
            equipAttrNumLb2:setAnchorPoint(ccp(0,0.5));
            self.bgLayer:addChild(equipAttrNumLb2)
            equipAttrNumLb2:setColor(G_ColorGreen)
            index=index+1
            local temW = equipAttrNameLb2:getContentSize().width-equipAttrNumLb2:getContentSize().width
            equipAttrNameLb2:setPosition(ccp(equipIconSp2:getPositionX()+temW/2,py1))
            equipAttrNumLb2:setPosition(ccp(equipIconSp2:getPositionX()+temW/2,py1))
        end
    end
    local awakenLv = heroEquipVoApi:getAwakenLevelByEidAndIndex(hid,eid)
    if eid=="e1" and awakenLv==1 then
        local skillNameStr=""
        local skillDesStr = ""
        local skillList=heroEquipVoApi:getSkillList(hid,eid)
        if skillList then
            for k,v in pairs(skillList) do
                local lvStr,value,isMax,skillLevel=heroVoApi:getHeroSkillLvAndValue(hid,v,productOrder,true)
                skillNameStr=getlocal(heroSkillCfg[v].name)
                -- skillDesStr=getlocal(heroSkillCfg[v].des)
                skillDesStr=heroVoApi:getHeroSkillDescStr(v,{hid=hid, productOrder=productOrder})
            end
            local titleStr = getlocal("equip_skill_tip1",{skillNameStr})
            local skillTitleLb = GetTTFLabelWrap(titleStr,G_t5,CCSize(self.bgLayer:getContentSize().width-60, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            skillTitleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,titleBgY))
            self.bgLayer:addChild(skillTitleLb)
        end
        
    end
    

    local function confirmHandler()
        PlayEffect(audioCfg.mouseClick)
        if mvTb then
            for k,v in pairs(mvTb) do
                if v and v[1] and v[2] then
                    v[1]:stopAllActions()
                    v[2]:stopAllActions()
                end
                v = nil
            end
            mvTb=nil
        end
        return self:close()
    end
    local confirmBtnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",confirmHandler,2,getlocal("confirm"),25)
    -- confirmBtnItem:setPosition(ccp(self.dialogLayer:getContentSize().width/2,25))
    -- confirmBtnItem:setAnchorPoint(ccp(0.5,0))
     
    local confirmBtnMenu = CCMenu:createWithItem(confirmBtnItem)
    confirmBtnMenu:setTouchPriority(-(layerNum-1)*20-4)
    confirmBtnMenu:setPosition(ccp(self.bgSize.width/2,90))
    self.bgLayer:addChild(confirmBtnMenu,2)


    self:addForbidSp(self.bgLayer,size,layerNum)
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end



-- 装备探索，点击关卡的小面板
-- chapterId章节id,pointId关卡id
function smallDialog:showExplorePointDialog(allReward,chapterId,pointId,curStarNum,maxStarNum,layerNum,callBack)
      local sd=smallDialog:new()
      local dialog=sd:initExplorePointDialog(allReward,chapterId,pointId,curStarNum,maxStarNum,layerNum,callBack)
      return sd
end
function smallDialog:initExplorePointDialog(allReward,chapterId,pointId,curStarNum,maxStarNum,layerNum,callBack)
    self.layerNum=layerNum
    self.isTouch=true
    self.isUseAmi=true
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceWar2/allianceWar2.plist")
    local function touchHandler()
        
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("TankInforPanel.png",CCRect(130, 50, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)

    local size=CCSizeMake(600,560)
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceWar2/allianceWar2.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceWar2/allianceWar2.pvr.ccz")
        if pointId==5 then
            if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
                CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ar/hero_icon_ar.plist")
                CCTextureCache:sharedTextureCache():removeTextureForKey("ar/hero_icon_ar.png")
            end
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons1.plist")--英雄头像
            CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroIcons1.png")
        end
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(ccp(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local titleStr = getlocal("check_point_title",{pointId})--heroEquipChallengeVoApi:getLocalPointName(chapterId,pointId)
    local titleLb=GetTTFLabelWrap(titleStr,G_t1,CCSize(self.bgLayer:getContentSize().width-40, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-37))
    titleLb:setAnchorPoint(ccp(0.5,1));
    self.bgLayer:addChild(titleLb)
    -- titleLb:setColor(G_ColorYellowPro)
    
    local function touch( ... )
        -- body
    end
    local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("allianceWar2_reward_bg.png",CCRect(40, 40, 10, 10),touch)
    bgSp:setAnchorPoint(ccp(0,1))
    bgSp:setContentSize(CCSizeMake(560,350))
    bgSp:setPosition(ccp(20,titleLb:getPositionY()-titleLb:getContentSize().height-25))
    self.bgLayer:addChild(bgSp)

    local starSpace=100
    for j=1,maxStarNum do
        local starSp
        if curStarNum>=j then
            starSp=CCSprite:createWithSpriteFrameName("StarIcon.png")
        else
            starSp=CCSprite:createWithSpriteFrameName("gameoverstar_black.png")
        end
        starSp:setAnchorPoint(ccp(0.5,1))
        starSp:setScale(70/starSp:getContentSize().width)
        local px=bgSp:getContentSize().width/2-starSpace/2*(maxStarNum-1)+starSpace*(j-1)
        local py=bgSp:getContentSize().height-10
        starSp:setPosition(ccp(px,py))
        bgSp:addChild(starSp,1)
    end

    local lineSp = CCSprite:createWithSpriteFrameName("battle_result_line.png");
    lineSp:setAnchorPoint(ccp(0.5,0.5));
    lineSp:setPosition(bgSp:getContentSize().width/2,bgSp:getContentSize().height-85)
    bgSp:addChild(lineSp)
    lineSp:setScaleX((bgSp:getContentSize().width-30)/lineSp:getContentSize().width)

    local curNum,maxNum = heroEquipChallengeVoApi:getPointAttackNum(chapterId,pointId)
    local numLb = GetTTFLabelWrap(getlocal("equip_explore_num",{curNum.."/"..maxNum}),G_t5,CCSize(bgSp:getContentSize().width-20, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    numLb:setAnchorPoint(ccp(0,1))
    numLb:setPosition(ccp(15,bgSp:getContentSize().height-95))
    bgSp:addChild(numLb)
    if curNum <= 0 then
        numLb:setColor(G_ColorRed)
    end

    local costEnergyNumLb = GetTTFLabelWrap(getlocal("equip_cost_energy",{heroEquipChallengeVoApi:getUseEnergyNum()}),G_t5,CCSize(bgSp:getContentSize().width-20, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    costEnergyNumLb:setAnchorPoint(ccp(0,1))
    costEnergyNumLb:setPosition(ccp(15,numLb:getPositionY()-numLb:getContentSize().height-5))
    bgSp:addChild(costEnergyNumLb)

    local sid=heroEquipChallengeVoApi:getPointIdByChapterIdAndIndex(chapterId,pointId)
    local xpReward = hChallengeCfg.list[sid].clientReward.base
    local award2 = FormatItem(xpReward)
    local xpLb 
    if award2 then
        -- xpLb = GetTTFLabelWrap(getlocal("sample_prop_name_e1").."："..award2[1].num,G_t5,CCSize(bgSp:getContentSize().width-20, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        xpLb = GetTTFLabel(getlocal("sample_prop_name_e1").."："..award2[1].num,20)
        xpLb:setAnchorPoint(ccp(0,1))
        xpLb:setPosition(ccp(15,costEnergyNumLb:getPositionY()-costEnergyNumLb:getContentSize().height-5))
        bgSp:addChild(xpLb)

        local addValue = strategyCenterVoApi:getAttributeValue(12)
        if addValue and addValue > 0 then
            local addValueLb = GetTTFLabel("+" .. math.ceil(award2[1].num * addValue), 20)
            addValueLb:setAnchorPoint(ccp(0, 0.5))
            addValueLb:setPosition(ccp(xpLb:getPositionX() + xpLb:getContentSize().width, xpLb:getPositionY() - xpLb:getContentSize().height / 2))
            addValueLb:setColor(G_ColorGreen)
            bgSp:addChild(addValueLb)
        end
    end
    

    local propLb = GetTTFLabelWrap(getlocal("equip_explore_prop"),G_t5,CCSize(bgSp:getContentSize().width-20, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    propLb:setAnchorPoint(ccp(0,1))
    if xpLb then
        propLb:setPosition(ccp(15,xpLb:getPositionY()-xpLb:getContentSize().height-5))
    else
        propLb:setPosition(ccp(15,costEnergyNumLb:getPositionY()-costEnergyNumLb:getContentSize().height-5))
    end
    
    bgSp:addChild(propLb)
    -- propLb:setColor(G_ColorYellowPro)

    local award2 = FormatItem(allReward)
    local award = {}
    for k,v in pairs(award2) do
        if v.type and v.type=="h" and v.eType and v.eType=="s" then
            v.sort=1
        elseif v.id and (v.id>=451 and v.id<=468) then
            v.sort=2
        elseif v.id and (v.id>=469 and v.id<=499) then
            v.sort=3
        elseif v.id and (v.id>=446 and v.id<=450) then
            v.sort=4           
        end

        table.insert(award,v)
    end
    local function sortB(a,b)
        if a and b and a.sort and b.sort then
            return a.sort<b.sort
        end
    end
    table.sort(award,sortB)
    local isMoved=false
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return #award
        elseif fn=="tableCellSizeForIndex" then
            local cellWidth=120
            local cellHeight=120
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local function cellClick( ... )
                
            end

            if award and award[idx+1] then
                -- for k,v in pairs(award) do
                    local v = award[idx+1]
                    local icon,iiScale=G_getItemIcon(v,100,true,layerNum+1,cellClick,nil,nil,nil,nil,nil,100)
                    icon:setTouchPriority(-(layerNum-1)*20-4)
                    local px,py=60,60
                    icon:setPosition(ccp(px,py))
                    icon:setAnchorPoint(ccp(0.5,0.5))
                    cell:addChild(icon)

                    local num=v.num
                    local numLb=GetTTFLabel("x"..FormatNumber(num),G_t5)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setPosition(ccp(icon:getContentSize().width-10,5))
                    icon:addChild(numLb,1)
                    numLb:setScale(1/iiScale)
                -- end
                
            end

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local cellWidth=bgSp:getContentSize().width-120
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.refreshData.tableView=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(cellWidth,120),nil)
    self.refreshData.tableView:setTableViewTouchPriority(-(layerNum-1)*20-5)
    self.refreshData.tableView:setPosition(ccp(60,0))
    bgSp:addChild(self.refreshData.tableView,2)
    self.refreshData.tableView:setMaxDisToBottomOrTop(120)


    local function touchCallback(tag,object)
        -- 检测是否还有攻击次数
        if curNum<=0 then
            local curResetNum,maxResetNum,gold,vipLevel,maxVipLevel=heroEquipChallengeVoApi:getResetNumAndGold(chapterId,pointId)
            if curResetNum>=maxResetNum then
                if vipLevel>=maxVipLevel then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("equip_sweep_tip2"),nil,self.layerNum+1)
                else
                    local str = getlocal("equip_sweep_tip2").."\n"..getlocal("equip_sweep_tip3",{vipLevel})
                    local function gotoVipHandler()
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        end
                        if newGuidMgr:isNewGuiding() then
                            do return end
                        end
                        vipVoApi:showRechargeDialog(self.layerNum+1,2)
                        PlayEffect(audioCfg.mouseClick)
                        self:close()
                    end
                    local function cancleCallBack()
                        self:close()
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoVipHandler,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1,nil,nil,cancleCallBack,getlocal("gotoVip"))
                end
            else
                local str2 = getlocal("equip_sweep_tip4",{gold,curResetNum})
                local function resetHandler()
                    local sid = heroEquipChallengeVoApi:getPointIdByChapterIdAndIndex(chapterId,pointId)
                    local function resetCallBack(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true then
                            if sData and sData.data and sData.data.hchallenge then
                                heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
                                --重置成功后刷新一下扫荡页面的攻打次数
                                curNum,maxNum = heroEquipChallengeVoApi:getPointAttackNum(chapterId,pointId)
                                tolua.cast(numLb,"CCLabelTTF"):setString(getlocal("equip_explore_num",{curNum.."/"..maxNum}))
                                if curNum <= 0 then
                                    numLb:setColor(G_ColorRed)
                                else
                                    numLb:setColor(G_ColorWhite)
                                end
                                --弹出重置攻打次数成功的飘窗
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("equip_buy_attacknum_success"),30)                      
                            end
                        end
                        --self:close()
                    end
                    if playerVoApi:getGems()<gold then 
                        GemsNotEnoughDialog(nil,nil,gold-playerVoApi:getGems(),self.layerNum+1,gold)
                        do
                            return
                        end
                    end
                    socketHelper:equipBuyrestnum(sid,resetCallBack)
                end
                local function cancleCallBack()
                    self:close()
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),resetHandler,getlocal("dialog_title_prompt"),str2,nil,self.layerNum+1,nil,nil,cancleCallBack)
            end
            return
        end
        local sid = heroEquipChallengeVoApi:getPointIdByChapterIdAndIndex(chapterId,pointId)
        --判断能量是否足够1次挑战的，否则没有必要继续
        if heroEquipChallengeVoApi:getUseEnergyNum()>playerVoApi:getEnergy() then
            --弹出购买能量成功的飘窗提示
            local function supplySuccess()
                eventDispatcher:dispatchEvent("equipExplore.dataChange",nil)     
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("energySupplySuccess"),30)
            end
            
            local function buyEnergy()
               --弹出能量不足，提示购买能量的页面           
                G_buyEnergy(self.layerNum+1,supplySuccess)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEnergy,getlocal("dialog_title_prompt"),getlocal("energyis0"),nil,self.layerNum+1)
            return
        end
        PlayEffect(audioCfg.mouseClick)
        self:close()
        local function callBack3()
            if callBack then
                callBack()
            end
        end
        require "luascript/script/game/scene/gamedialog/warDialog/tankStoryDialog"
        local td=tankStoryDialog:new(nil,nil,nil,nil,nil,{sid,callBack3})
        local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("goFighting"),true,7)
        sceneGame:addChild(dialog,7)
    end
    local btnMenu = CCMenu:create()
    local challengeBtn= GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",touchCallback,2,getlocal("alliance_challenge_fight"),25,11)
    btnMenu:addChild(challengeBtn)
    challengeBtn:setScale(0.9)
    
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(btnMenu)
    btnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2, 58))

    self:addForbidSp(self.bgLayer,size,layerNum)
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    return self.dialogLayer
end