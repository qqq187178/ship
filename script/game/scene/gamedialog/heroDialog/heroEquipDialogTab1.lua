heroEquipDialogTab1={}
function heroEquipDialogTab1:new(selectHeroIdx,heroVoList,callback,selectEquipIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.heroVo=nil                      --当前选择的将领
    self.selectedEquipSp=nil                --选中的武器sp
    self.equipInfoBgSp=nil
    self.selectHeroIdx=selectHeroIdx        --当前选择的将领索引
    self.heroVoList=heroVoList              --所有的将领vo数组
    self.containerSp=nil
    self.equipLevelLb=nil                 --是否在播放动画
    self.callback=callback
    self.selectEquipIdx=selectEquipIdx or 1 --当前选中的装备
    
    return nc
end


function heroEquipDialogTab1:init(layerNum)
    self.layerNum=layerNum
    self.bgLayer=CCLayer:create()
    self.heroVo=self.heroVoList[self.selectHeroIdx]
    self:switchHero()
    return self.bgLayer
end

function heroEquipDialogTab1:switchHero(selectHeroIdx, selectEquipIdx)
    self.selectEquipIdx=selectEquipIdx or 1 --当前选中的装备
    if selectHeroIdx and selectHeroIdx~=self.selectHeroIdx and self.callback then
        self.callback(self.heroVoList[selectHeroIdx])
    end
    if selectHeroIdx then
        self.selectHeroIdx=selectHeroIdx
        self.heroVo=self.heroVoList[self.selectHeroIdx]
    end
    if self.equipInfoBgSp then
        self.equipInfoBgSp:removeFromParentAndCleanup(true)
        self.equipInfoBgSp=nil
    end

    if self.containerSp then
        self.containerSp:removeFromParentAndCleanup(true)
        self.containerSp=nil
        for i,v in pairs(heroEquipVoApi:getHeroEidList()) do
            self["equipBgSp"..i] = nil
        end
    end
    self.containerSp=CCSprite:create()
    self.containerSp:setContentSize(CCSizeMake(G_SW,G_SH))
    self.containerSp:setAnchorPoint(ccp(0,0))
    self.containerSp:setPosition(0,0)
    self.bgLayer:addChild(self.containerSp)

    self:initTop()
    self:initEquipIcon(nil,nil,true)
end

function heroEquipDialogTab1:initTop()
    local hid = self.heroVo.hid
    local productOrder = self.heroVo.productOrder

    local bkgSy=G_SH-300
    local heroBkg=heroVoApi:getHeroIcon2(hid, productOrder, self.containerSp)
    heroBkg:setAnchorPoint(ccp(0.5,0.5))
    heroBkg:setPosition(G_SW*0.5, bkgSy)

    local fightValue=heroEquipVoApi:getEquipFight(hid,productOrder)
    self.equipFightLb=G_addLb(self.containerSp, ccp(G_SW*0.5, bkgSy-G_getH(heroBkg)*0.5-35), getlocal("equipFight")..fightValue, G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})

    local function leftPageHandler()
        local selectHeroIdx=self.selectHeroIdx
        if self.selectHeroIdx and self.selectHeroIdx<=1 then
            selectHeroIdx=SizeOfTable(self.heroVoList)
        else
            selectHeroIdx=self.selectHeroIdx-1
        end
        self:switchHero(selectHeroIdx)
    end
    local leftArrowSp=G_addSp(self.containerSp, ccp(160, bkgSy), "hero_equip_arrow.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=4, callFun=leftPageHandler, childNum=8})
    E_addEff2(leftArrowSp)

    local function rightPageHandler()
        local selectHeroIdx=self.selectHeroIdx
        if selectHeroIdx and selectHeroIdx>=SizeOfTable(self.heroVoList) then
            selectHeroIdx=1
        else
            selectHeroIdx=self.selectHeroIdx+1
        end
        self:switchHero(selectHeroIdx)
    end
    local rightArrowSp=G_addSp(self.containerSp, ccp(G_SW-160, bkgSy), "hero_equip_arrow.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=4, callFun=rightPageHandler, childNum=8})
    E_addEff2(rightArrowSp, true)
end

-- 
function heroEquipDialogTab1:initEquipIcon(showselectHeroIdx,eid,isInit)
    -- 6个装备区域
    local function inputHandler(hd,fn,idx)
       if self and self.selectedEquipSp and self["equipBgSp"..(idx-100)] then
            if self.selectedEquipSp then
                self.selectedEquipSp:setVisible(false)
            end
            self.selectedEquipSp = tolua.cast(self["equipBgSp"..(idx-100)]:getChildByTag(10),"CCSprite")
            if self.selectedEquipSp then
                self.selectedEquipSp:setVisible(true)
            end
            if (idx-100)==3 or (idx-100)==6 then
                self:showEquipInfo(idx-100,false)
            else
                self:showEquipInfo(idx-100,true)
            end
            self.selectEquipIdx=idx-100
            print("abc.....", self.selectEquipIdx)
       end
    end
    local iconW=G_is5x(100,70)
    local sy=G_SH-160
    local posTb={ccp(5,sy), ccp(G_SW-5-iconW,sy), ccp(5,sy-iconW-10), ccp(G_SW-5-iconW,sy-iconW-10), ccp(5,sy-(iconW+10)*2), ccp(G_SW-5-iconW,sy-(iconW+10)*2),}
    local iconSize = CCSizeMake(100,100)
    local function showEquipItem(i,v)
        local equipBgSp = heroEquipVoApi:getEquipIcon(self.heroVo.hid,iconSize,v,inputHandler,nil,self.heroVo.productOrder,1)    
        equipBgSp:setAnchorPoint(ccp(0,1))
        equipBgSp:setPosition(posTb[i])
        self.containerSp:addChild(equipBgSp,7)
        equipBgSp:setTag(i+100)
        self["equipBgSp"..i]=equipBgSp
        equipBgSp:setTouchPriority(-(self.layerNum-1)*20-2)
        return equipBgSp
    end

    for i,v in pairs(heroEquipVoApi:getHeroEidList()) do
        if self["equipBgSp"..i] then
            self["equipBgSp"..i]:removeFromParentAndCleanup(true)
            self["equipBgSp"..i]=nil
        end
        local equipIcon=showEquipItem(i,v)
        equipIcon:setScale(iconW/100)
        if isInit==true and i==self.selectEquipIdx then
            self.selectedEquipSp = tolua.cast(equipIcon:getChildByTag(10),"CCSprite")
            if self.selectedEquipSp then
                self.selectedEquipSp:setVisible(true)
            end
            self:showEquipInfo(i)--初始化时要初始化详细信息
        elseif showselectHeroIdx == i then 
            self.selectedEquipSp = tolua.cast(equipIcon:getChildByTag(10),"CCSprite")
            if self.selectedEquipSp then
                self.selectedEquipSp:setVisible(true)--强化或精工后按需刷新显示信息
            end
        end
    end
end

-- idx装备索引，isCommonEquip是否为普通装备，isCommonUpgrade是否为普通强化
function heroEquipDialogTab1:showEquipInfo(idx,isCommonEquip,isCommonUpgrade)
    local eid = heroEquipVoApi:getHeroEidList()[idx]
    local temH=G_SH-G_is5x(570,500)
    local btnAddy=G_is5x(0,-90)

    if self.equipInfoBgSp then
        self.equipInfoBgSp:removeFromParentAndCleanup(true)
        self.equipInfoBgSp=nil
    end
    self.equipInfoBgSp=G_addScale9Sp(self.containerSp, ccp(0, 0), "hero_info_bkg2.png", CCRect(320, 80, 1, 1), CCSizeMake(G_SW, G_SH-G_is5x(570,460)), {anchorCcp=ccp(0, 0)})

    local upgradeDescH = 30
    local equipIconY=30
    local lineY = 15

    local function touch( ... )
    end

    if isCommonEquip==nil then
        isCommonEquip=true
    end
    local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
    if isCommonUpgrade==nil then
        if lv>=maxLv then
            isCommonUpgrade=false
        else
            isCommonUpgrade=true
        end
    end
    
    self.equipLevelLb=nil
    self.exValueLb=nil
    self.upgradeTitleLb=nil

    -- local equipIconPic = heroEquipVoApi:getEquipIconPic(self.heroVo.hid,eid)
    self.equipBgSp = heroEquipVoApi:getEquipIcon(self.heroVo.hid,CCSizeMake(100,100),eid,function()end,nil,self.heroVo.productOrder,nil,nil,true) 
    self.equipBgSp:setAnchorPoint(ccp(0.5,1))
    self.equipBgSp:setPosition(ccp(180,temH-G_is5x(40, 0)))
    self.equipInfoBgSp:addChild(self.equipBgSp,2)

    local awakenLv=heroEquipVoApi:getAwakenLevelByEidAndIndex(self.heroVo.hid,eid)
    local awakenMaxLv=heroEquipVoApi:getAwakenMaxLevel(self.heroVo.hid,eid)
    for i=1,awakenMaxLv do
        local starSp
        if i<=awakenLv then
            starSp=CCSprite:createWithSpriteFrameName("StarIcon.png") 
        else
            starSp=CCSprite:createWithSpriteFrameName("gameoverstar_black.png") 
        end
        starSp:setAnchorPoint(ccp(0, 1))
        starSp:setScale(24/starSp:getContentSize().width)   
        starSp:setPosition(ccp(120+(i-1)*25,temH-equipIconY-G_getH(self.equipBgSp)-12))
        self.equipInfoBgSp:addChild(starSp)
    end

    local needWidth = 400
    if G_getCurChoseLanguage() =="ar" then
        needWidth =200
    end
    local equipNameLb = GetTTFLabelWrap(heroEquipVoApi:getEquipName(self.heroVo.hid,eid),G_t11,CCSize(needWidth, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    equipNameLb:setAnchorPoint(ccp(0,1))
    equipNameLb:setPosition(ccp(self.equipBgSp:getPositionX()+self.equipBgSp:getContentSize().width+20,temH-equipIconY-8))
    self.equipInfoBgSp:addChild(equipNameLb)
    local jinjieLv,maxJinjieLv,unEquipLevel=heroEquipVoApi:getJinjieLevelByEidAndIndex(self.heroVo.hid,eid,self.heroVo.productOrder)
    equipNameLb:setColor(heroEquipVoApi:getEquipNameColor(jinjieLv))
    
    local levelStr = getlocal("RankScene_level")..":"..lv.."/"..maxLv
    self.equipLevelLb = GetTTFLabel(levelStr,G_t11)
    self.equipLevelLb:setAnchorPoint(ccp(0.5,0.5))
    self.equipLevelLb:setPosition(ccp(equipNameLb:getPositionX()+self.equipLevelLb:getContentSize().width/2,equipNameLb:getPositionY()-equipNameLb:getContentSize().height-equipIconY))
    self.equipInfoBgSp:addChild(self.equipLevelLb)

    local attList=heroEquipVoApi:getAttList(self.heroVo.hid,eid,nil,self.heroVo.productOrder)
    local linePy = 1
    if attList and SizeOfTable(attList)>0 then
        local index = 0
        for k,v in pairs(attList) do
            local propertyStr = v["lb"][1]..":+"..v.value
            -- if k~="first" then
            if v["key"]~="first" then    
                propertyStr = v["lb"][1]..":+"..(v.value).."%"
            end
            self["equipPropertyLb"..index] = GetTTFLabelWrap(propertyStr,G_t11,CCSize(needWidth, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            local py1 = self.equipLevelLb:getPositionY()-self.equipLevelLb:getContentSize().height/2-(self["equipPropertyLb"..index]:getContentSize().height+5)*index-5
            self["equipPropertyLb"..index]:setAnchorPoint(ccp(0,1))
            self["equipPropertyLb"..index]:setPosition(ccp(equipNameLb:getPositionX(),py1))
            self.equipInfoBgSp:addChild(self["equipPropertyLb"..index])  
            index=index+1  
            linePy=py1-35-lineY
        end
    end

    local titleBg=G_addScale9Sp(self.equipInfoBgSp, ccp(0, linePy), "hero_info_bkg1.png", CCRect(10, 15, 1, 1), CCSizeMake(G_SW-10, 190+btnAddy*0.6-20), {anchorCcp=ccp(0, 1), childNum=1})

    local upgradeTitleStr = ""
    
    local xpIconPic
    if isCommonUpgrade==true then
        local upgradeDescParam = ""
        if eid=="e5" then
            xpIconPic="icon_exp_e2.png"
            upgradeDescParam=getlocal("equip_upgrade_Desc2")
        elseif eid=="e6" then
            xpIconPic="icon_exp_e3.png"
            upgradeDescParam=getlocal("equip_upgrade_Desc3")
        else
            xpIconPic="icon_exp_e1.png"
            upgradeDescParam=getlocal("equip_upgrade_Desc1")
        end
        local upgradeDescStr = ""
        local upCostItemArr,xpValue,needXpNum,xpname = heroEquipVoApi:getUpCostProp(self.heroVo.hid,eid)    
        
        upgradeDescStr=getlocal("equip_upgrade_Desc").."\n"..upgradeDescParam
        upgradeTitleStr=""..xpValue

        local strSize2 = G_t5
        local strPos2 = G_getLS(60, 200)

        local xpIconSp1=CCSprite:createWithSpriteFrameName(xpIconPic)
        xpIconSp1:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2,titleBg:getPositionY()-45))
        self.equipInfoBgSp:addChild(xpIconSp1,3)
        xpIconSp1:setScale(0.5)

        local hasLb = GetTTFLabelWrap(getlocal("propOwned"),G_t4,CCSize(self.equipInfoBgSp:getContentSize().width-60, 0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
        hasLb:setAnchorPoint(ccp(1,0.5))
        hasLb:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2-xpIconSp1:getContentSize().width*0.5,titleBg:getPositionY()-45))
        self.equipInfoBgSp:addChild(hasLb,3)
        -- hasLb:setColor(G_ColorYellowPro)

        self.upgradeTitleLb = GetTTFLabelWrap(upgradeTitleStr,G_t5,CCSize(self.equipInfoBgSp:getContentSize().width*0.5-strPos2, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        self.upgradeTitleLb:setAnchorPoint(ccp(0,0.5))
        self.upgradeTitleLb:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2+xpIconSp1:getContentSize().width*0.5,titleBg:getPositionY()-45))
        self.equipInfoBgSp:addChild(self.upgradeTitleLb,3)
        -- self.upgradeTitleLb:setColor(G_ColorYellowPro)
        
        local upgradeDescLb = GetTTFLabelWrap(upgradeDescStr,strSize2,CCSize(self.equipInfoBgSp:getContentSize().width-20, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        upgradeDescLb:setAnchorPoint(ccp(0.5,1))
        upgradeDescLb:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2,titleBg:getPositionY()-titleBg:getContentSize().height/2))
        self.equipInfoBgSp:addChild(upgradeDescLb,3)
        
        -- 判断是否已经达到最大等级
        local maxUpLv = heroEquipVoApi:getCanUpgradeMaxUpLevel(unEquipLevel)
        if maxUpLv<=lv then

            local maxLvLb = GetTTFLabelWrap(getlocal("equip_maxLv1"),G_t5,CCSize(self.equipInfoBgSp:getContentSize().width-20, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            maxLvLb:setAnchorPoint(ccp(0.5,0.5))
            maxLvLb:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2,(upgradeDescLb:getPositionY() - upgradeDescLb:getContentSize().height)/2-30))
            self.equipInfoBgSp:addChild(maxLvLb,3)
            -- maxLvLb:setColor(G_ColorYellowPro)
            return
        end

        local function touchCallback(tag,object)
            local upCostItemArr2,xpValue2,needXpNum2,xpname2 = heroEquipVoApi:getUpCostProp(self.heroVo.hid,eid)
            if tonumber(needXpNum2)>tonumber(xpValue2) then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_equipXp",{xpname}),28)
                return
            end
            local function upgradeHandler(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.equip then
                        heroEquipVoApi:formatData(sData.data.equip)
                        self:showEquipInfo(idx,isCommonEquip)
                        self:initEquipIcon(idx,eid)
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("equip_grow_success"),28)
                    end
                end
            end
            if tag==20 then
                socketHelper:equipUpgrade(self.heroVo.hid,eid,2,upgradeHandler)
            else
                socketHelper:equipUpgrade(self.heroVo.hid,eid,1,upgradeHandler)
            end
        end

        local btnMenu = CCMenu:create()
        local xpIconPx=self.equipInfoBgSp:getContentSize().width/2
        local upgradeBtn= GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",touchCallback,2,getlocal("super_weapon_rebuildAuto"),22)
        btnMenu:addChild(upgradeBtn)
        upgradeBtn:setTag(20)
        xpIconPx=self.equipInfoBgSp:getContentSize().width/7*5-20
        local upgradeAllBtn= GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",touchCallback,2,getlocal("super_weapon_rebuild"),22,11)
        btnMenu:addChild(upgradeAllBtn)
        upgradeAllBtn:setTag(21)
        
        btnMenu:alignItemsHorizontallyWithPadding(50)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        self.equipInfoBgSp:addChild(btnMenu)
        btnMenu:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2, 120+btnAddy))

        for k,v in pairs(upCostItemArr) do
            local xpIconSp=CCSprite:createWithSpriteFrameName(xpIconPic)
            xpIconSp:setPosition(ccp(xpIconPx,148+btnAddy))
            self.equipInfoBgSp:addChild(xpIconSp)
            xpIconSp:setAnchorPoint(ccp(1,0))
            xpIconSp:setScale(0.35)

            self.exValueLb = GetTTFLabelWrap(v.num.."",G_t13,CCSize(150, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)    
            self.exValueLb:setAnchorPoint(ccp(0,0))
            self.exValueLb:setPosition(ccp(xpIconPx,148+btnAddy))
            self.equipInfoBgSp:addChild(self.exValueLb)
            if xpValue<v.num then
                self.exValueLb:setColor(G_notOwnedColor)
            end
        end
    else
        local costProp = heroEquipVoApi:getJinjieCostProp(self.heroVo.hid,eid,self.heroVo.productOrder)
        local ifCanJinjie = true
        local pointValue = 0
        if isCommonEquip==true then
            upgradeTitleStr=getlocal("equip_upgrade_cost")
            local upgradeTitleLb = GetTTFLabelWrap(upgradeTitleStr,G_t4,CCSize(self.equipInfoBgSp:getContentSize().width-60, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            upgradeTitleLb:setAnchorPoint(ccp(0.5,0.5))
            upgradeTitleLb:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2,titleBg:getPositionY()-25))
            self.equipInfoBgSp:addChild(upgradeTitleLb,3)
            -- upgradeTitleLb:setColor(G_ColorYellowPro)
        else
            local award = FormatItem(costProp)
            if eid=="e5" then
                pointValue=arenaVoApi:getPoint()
                upgradeTitleStr=""..pointValue
                xpIconPic="icon_medal_sports.png"
            elseif eid=="e6" then
                pointValue=expeditionVoApi:getPoint()
                upgradeTitleStr=""..pointValue
                xpIconPic="expeditionPoint.png"
            end    
            local xpIconSp1=CCSprite:createWithSpriteFrameName(xpIconPic)
            xpIconSp1:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2,titleBg:getPositionY()-45))
            self.equipInfoBgSp:addChild(xpIconSp1,3)
            xpIconSp1:setScale(0.5)

            local hasLb = GetTTFLabelWrap(getlocal("propOwned"),G_t5,CCSize(self.equipInfoBgSp:getContentSize().width-60, 0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
            hasLb:setAnchorPoint(ccp(1,0.5))
            hasLb:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2-40,titleBg:getPositionY()-45))
            self.equipInfoBgSp:addChild(hasLb,3)
            -- hasLb:setColor(G_ColorYellowPro)

            self.upgradeTitleLb = GetTTFLabelWrap(upgradeTitleStr,G_t5,CCSize(self.equipInfoBgSp:getContentSize().width-60, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            self.upgradeTitleLb:setAnchorPoint(ccp(0,0.5))
            self.upgradeTitleLb:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2+40,titleBg:getPositionY()-45))
            self.equipInfoBgSp:addChild(self.upgradeTitleLb,3)
            -- self.upgradeTitleLb:setColor(G_ColorYellowPro)
        end
        
        
        

        -- 判断是否已经达到最大等级
        local maxUpLv = heroEquipVoApi:getCanUpgradeMaxUpLevel(unEquipLevel)
        if maxUpLv<=lv then

            local maxLvLb = GetTTFLabelWrap(getlocal("equip_maxLv1"),G_t5,CCSize(self.equipInfoBgSp:getContentSize().width-20, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            maxLvLb:setAnchorPoint(ccp(0.5,0.5))
            maxLvLb:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2,titleBg:getPositionY()-G_getH(titleBg)*0.5-30))
            self.equipInfoBgSp:addChild(maxLvLb,3)
            -- maxLvLb:setColor(G_ColorYellowPro)
            return
        end
        
        if isCommonEquip==true then
            -- 进阶消耗的道具
            local costProp = heroEquipVoApi:getJinjieCostProp(self.heroVo.hid,eid,self.heroVo.productOrder)
            if costProp==nil then
                return
            end
            local award = FormatItem(costProp)
            local propNum = SizeOfTable(award)
            local function sortA(a,b)
                if a and b and a.id and b.id then
                    return a.id < b.id
                end
            end
            table.sort( award, sortA )
            
            for i,v in pairs(award) do
                local item = v
                local curNum = bagVoApi:getItemNumId(item.id)
                local needNum = item.num
                local isShowInfo = true
                if curNum<needNum then
                    isShowInfo = false
                end
                local function showInfoHandler()
                    local function callback2()
                        --刷新当前将领装备页面
                        if idx == 3 or idx == 6 then
                            self:showEquipInfo(idx,false)
                        else
                            self:showEquipInfo(idx,true)
                        end

                    end

                    if curNum<needNum then
                        local challangeList,rtype=heroEquipVoApi:getPropChannelList(item.id)
                        if self:checkBag(item.key, callback2, needNum-curNum)==true then
                        elseif #challangeList>0 then
                            smallDialog:showHeroEquipPropJumpDialog(item,curNum,needNum,challangeList,rtype,self.layerNum+1,callback2)
                        end
                    end
                end
                local icon = G_getItemIcon(item,100,isShowInfo,self.layerNum+1,showInfoHandler)
                icon:ignoreAnchorPointForPosition(false)
                icon:setAnchorPoint(ccp(0.5,1))
                local xSpace = icon:getContentSize().width+10
                local px=self.equipInfoBgSp:getContentSize().width/2-xSpace/2*(propNum-1)+xSpace*(i-1)
                icon:setPosition(ccp(px,titleBg:getPositionY()-upgradeDescH-20))
                icon:setIsSallow(false)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                self.equipInfoBgSp:addChild(icon,1)
                icon:setTag(i)

                local propNumLb = GetTTFLabelWrap(curNum.."/"..needNum,G_t5,CCSize(icon:getContentSize().width, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                propNumLb:setAnchorPoint(ccp(0.5,0))
                propNumLb:setPosition(ccp(icon:getContentSize().width/2,10))
                icon:addChild(propNumLb,2)
                if curNum<needNum then
                    propNumLb:setColor(G_ColorRed)
                    ifCanJinjie=false
                    local function tmpFunc( ... )
                        -- body
                    end
                    local maskSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,2,2),tmpFunc)
                    maskSp:setPosition(getCenterPoint(icon))
                    maskSp:setScale(icon:getContentSize().width/maskSp:getContentSize().width)
                    icon:addChild(maskSp)
                    local addSp=LuaCCScale9Sprite:createWithSpriteFrameName("ProduceTankIconMore.png",CCRect(10,10,2,2),tmpFunc)
                    addSp:setPosition(getCenterPoint(icon))
                    icon:addChild(addSp,1)
                end
                
            end
        else
            local lbSize=G_t5
            local award = FormatItem(costProp)
            if award then
                local propname = award[1].name 
                local upgradeDescStr = getlocal("equip_upgrade_cost1",{heroEquipVoApi:getEquipName(self.heroVo.hid,eid),propname})
                upgradeDescStr=upgradeDescStr.."\n"..getlocal("get_equipXp_channel"..idx)
                local upgradeDescLb = GetTTFLabelWrap(upgradeDescStr,lbSize,CCSize(self.equipInfoBgSp:getContentSize().width-20, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                upgradeDescLb:setAnchorPoint(ccp(0.5,1))
                upgradeDescLb:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2,titleBg:getPositionY()-titleBg:getContentSize().height/2-upgradeDescH+20))
                self.equipInfoBgSp:addChild(upgradeDescLb,3)
            end
            local xpIconPx=self.equipInfoBgSp:getContentSize().width/2
            for k,v in pairs(award) do
                local xpIconSp=CCSprite:createWithSpriteFrameName(xpIconPic)
                xpIconSp:setPosition(ccp(xpIconPx,145))
                self.equipInfoBgSp:addChild(xpIconSp)
                xpIconSp:setAnchorPoint(ccp(1,0))
                xpIconSp:setScale(0.32)

                self.exValueLb = GetTTFLabelWrap(v.num.."",G_t5,CCSize(150, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)    
                self.exValueLb:setAnchorPoint(ccp(0,0))
                self.exValueLb:setPosition(ccp(xpIconPx,148))
                self.equipInfoBgSp:addChild(self.exValueLb)
                if pointValue<v.num then
                    self.exValueLb:setColor(G_ColorRed)
                    ifCanJinjie=false
                end
            end
        end
        
        local function touchCallback2(tag,object)
            --判断能不能进阶
            local canAdvance,errorCode = heroEquipVoApi:checkIfCanUpOrJinjie(self.heroVo.hid,eid,self.heroVo.productOrder)
            if canAdvance == false then
                if(errorCode==3 or errorCode==4)then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage9033"),nil,self.layerNum + 1)
                else
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("backstage18002"),nil,self.layerNum + 1)
                end
                return
            end

            if ifCanJinjie==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_prop1"),28)
                return
            end


            local function advanceHandler(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.equip then
                        heroEquipVoApi:formatData(sData.data.equip)
                        local lv3,maxLv3 = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
                        if lv3<maxLv3 then
                            self:showEquipInfo(idx,isCommonEquip)
                        end
                        self:initEquipIcon(idx,eid)
                        --装备进阶成功后，弹出进阶弹板
                        local titleStr = getlocal("equip_upgrade_success")
                        smallDialog:showHeroEquipUpgradeDialog(self.heroVo.hid,eid,self.heroVo.productOrder,titleStr,self.layerNum+1,nil,true)
                    end
                end
            end
            socketHelper:equipAdvance(self.heroVo.hid,eid,advanceHandler)
        end
        local upgradeBtn= GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",touchCallback2,2,getlocal("super_weapon_lvUp"),22)
        local btnMenu = CCMenu:create()
        btnMenu:addChild(upgradeBtn)
        btnMenu:alignItemsHorizontallyWithPadding(50)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
        self.equipInfoBgSp:addChild(btnMenu)
        btnMenu:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2, 120+btnAddy))
    end
   
end

function heroEquipDialogTab1:checkBag(pid, callFun, needNum)
    require "luascript/script/config/gameconfig/heroEquipMatchPropCfg"
    local tb=heroEquipMatchPropCfg.propList[pid]
    if tb then
        for k,v in pairs(tb) do
            local hasNum=bagVoApi:getItemNumId(tonumber(RemoveFirstChar(v)))
            if hasNum>0 then
                local function useMutiSelectCallBack()
                    if callFun then
                        callFun()
                    end
                end
                smallDialog:showMutilSelectOnePropDialog(v,propCfg[v].mutiSelect,self.layerNum+1,getlocal(propCfg[v].name),useMutiSelectCallBack,math.min(needNum, hasNum))
                return true
            end
        end
    end
    return false
end

function heroEquipDialogTab1:tick()

end

function heroEquipDialogTab1:dispose()
    
    if self.equipInfoBgSp then
        self.equipInfoBgSp:removeFromParentAndCleanup(true)
        self.equipInfoBgSp=nil
    end
    if self.containerSp then
        self.containerSp:removeFromParentAndCleanup(true)
        self.containerSp=nil
    end
    self.bgLayer:removeFromParentAndCleanup(true)
    self.layerNum=nil
    self.bgLayer=nil
    self.equipLevelLb=nil                 --是否在播放动画

    self.heroVo=nil                      --当前选择的将领
    self.selectedEquipSp=nil                --选中的武器sp
    self.selectHeroIdx=nil        --当前选择的将领索引
    self.heroVoList=nil              --所有的将领vo数组
    self.callback=nil
end