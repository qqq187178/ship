powerGuideSmallDialog=smallDialog:new()

function powerGuideSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerNum = nil -- 层级
    nc.bgSize = nil
    nc.classIndex = nil
    nc.classData = nil
    nc.callBack = nil
    nc.tv = nil
    nc.isRemovePlist = nil
    return nc
end


--layerNum:层次
function powerGuideSmallDialog:init(layerNum,classIndex,classData,nameStr,callFun)
    self.layerNum = layerNum
    self.classIndex = classIndex
    self.classData = classData
    self.callBack = callFun

    if self.classIndex == powerGuideVoApi.CLASS_hero then
        if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
        end
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons2.plist")
    elseif self.classIndex == powerGuideVoApi.CLASS_accessory then
    elseif self.classIndex == powerGuideVoApi.CLASS_alienweapon then--异星武器
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienWeapon/alienWeaponImage1.plist")
    end

    self.bgSize=CCSizeMake(560,670)

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.dialogLayer:addChild(self.bgLayer,2)

    local function close()
        PlayEffect(audioCfg.mouseClick)    
        self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close)
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    closeBtnItem:setPosition(self.bgSize.width - 30,self.bgSize.height - 23)
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(0,0)
    dialogBg:addChild(closeBtn)


    -- 点击阴影区域关闭面板
    local function touchBackSpFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    -- 非面板区域的阴影
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchBackSpFunc)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(50)
    touchDialogBg:setAnchorPoint(ccp(0.5,0.5))
    touchDialogBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.dialogLayer:addChild(touchDialogBg,1)

    local titleLb=GetTTFLabel(nameStr,G_t4)
    titleLb:setColor(G_tabTitleColorSelected)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-23))
    dialogBg:addChild(titleLb)

    local tvX,tvY=10,25
    local tvHeight = self.bgSize.height-55-25
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width-20,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(tvX,tvY))
    self.tv:setMaxDisToBottomOrTop(110)
    dialogBg:addChild(self.tv,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
end


function powerGuideSmallDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.classData ~= nil then
            return SizeOfTable(self.classData)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight = 180
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            cellHeight =220
        end
        return  CCSizeMake(self.bgSize.width-20,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth = self.bgSize.width-20
        local cellHeight = 180
        local minH=0
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            cellHeight =220
            minH=30
        end
        local itemIndex = idx+1
        local itemData = self.classData[itemIndex]
        if itemData then
            local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(15,15,2,2),function () end)
            backSprie:setContentSize(CCSizeMake(cellWidth, cellHeight-5))
            backSprie:ignoreAnchorPointForPosition(false)
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setPosition(ccp(0,5))
            cell:addChild(backSprie,1)
            
            local function onClickIcon(object,fn,tag)
                if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                      do return end
                    else
                      base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    self:showCellTip(tag)
                end
            end
            local percent = itemData[1]
            local clickable

            --部分图标显示时再计算，减轻数据计算时的压力
            local  upStr,downStr,icon,picStr,addBg,clickable = self:getShowIcon(itemIndex,onClickIcon,itemData)
            
            if clickable == nil then--在当前页面不能判断是否可点击的才在统一数据计算时计算
                clickable  = itemData[2]
            end

            if icon == nil and picStr == nil then
                if type(itemData[4])=="string" then
                    picStr = itemData[4]
                elseif type(itemData[4])=="table" then
                    picStr = itemData[4][1]
                    addBg = itemData[4][2]
                end
            end

            if upStr == nil and itemData[5] then
                upStr = itemData[5]
            end

            if downStr == nil and itemData[3] then
                downStr = itemData[3]
            end
            
            if picStr then
                if addBg then
                    icon = LuaCCSprite:createWithSpriteFrameName(addBg,onClickIcon)

                    local icon1 = LuaCCSprite:createWithSpriteFrameName(picStr,onClickIcon)
                    local max = math.max(icon1:getContentSize().width,icon1:getContentSize().height)
                    if self.classIndex == powerGuideVoApi.CLASS_armyUniform then 
                        icon1:setScale(0.85)
                    elseif self.classIndex == powerGuideVoApi.CLASS_dockRefit then
                    else
                        icon1:setScale((icon:getContentSize().width - 15)/max)
                    end
                    icon1:setPosition(getCenterPoint(icon))
                    icon:addChild(icon1,2)
                else 
                    icon = LuaCCSprite:createWithSpriteFrameName(picStr,onClickIcon)
                end 
            end

            if icon then
                icon:setScale(100/icon:getContentSize().width)
                icon:setPosition(ccp(60,cellHeight/2+minH))
                icon:setTag(itemIndex)
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                cell:addChild(icon,2)
            end

            local upLb=GetTTFLabelWrap(upStr,G_t4,CCSizeMake(G_VisibleSizeWidth-350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
            upLb:setAnchorPoint(ccp(0,0))
            upLb:setPosition(ccp(120,cellHeight/2+22+minH))
            cell:addChild(upLb,3)

            AddProgramTimer(cell,ccp(0,0),518,nil,nil,"VipIconYellowBarBg.png","VipIconYellowBar.png",519)

            
            percent = percent * 100
            local powerBar = tolua.cast(cell:getChildByTag(518),"CCProgressTimer")
            powerBar:setScaleX(280/powerBar:getContentSize().width)
            powerBar:setScaleY(40/powerBar:getContentSize().height)
            powerBar:setAnchorPoint(ccp(0,0.5))
            powerBar:setPosition(ccp(115,cellHeight/2+minH))
            powerBar:setPercentage(percent)

            local powerBarBg=tolua.cast(cell:getChildByTag(519),"CCSprite")
            powerBarBg:setScaleX(280/powerBarBg:getContentSize().width)
            powerBarBg:setScaleY(40/powerBarBg:getContentSize().height)
            powerBarBg:setAnchorPoint(ccp(0,0.5))
            powerBarBg:setPosition(ccp(115,cellHeight/2+minH))

            local percentLb=GetTTFLabel(string.format("%.2f",percent).."%",23)
            percentLb:setAnchorPoint(ccp(0.5,0.5))
            percentLb:setPosition(G_VisibleSizeWidth/2-60,cellHeight/2+minH)
            cell:addChild(percentLb,4)


            local lbSize=23
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                lbSize=20
            end
            local downLb=GetTTFLabelWrap(downStr,G_t11,CCSizeMake(G_VisibleSizeWidth-350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            downLb:setAnchorPoint(ccp(0,1))
            downLb:setPosition(ccp(120,cellHeight/2-22+minH))
            cell:addChild(downLb,5)


            local function onClickGoto(tag,object)
              if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                  do return end
                else
                  base.setWaitTime=G_getCurDeviceMillTime()
                end
                if self.callBack then
                    if self.classIndex == powerGuideVoApi.CLASS_hero then
                        if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
                            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ar/hero_icon_ar.plist")
                            CCTextureCache:sharedTextureCache():removeTextureForKey("ar/hero_icon_ar.png")
                        end
                        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons1.plist")--英雄头像
                        CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroIcons1.png")

                        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons2.plist")--英雄头像
                        CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroIcons2.png")
                    elseif self.classIndex == powerGuideVoApi.CLASS_accessory then
                    elseif self.classIndex == powerGuideVoApi.CLASS_alienweapon then--异星武器
                        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienWeapon/alienWeaponImage1.plist")
                        CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienWeapon/alienWeaponImage1.pvr.ccz")
                    end
                    self.isRemovePlist = true
                    self.callBack(self.classIndex,tag)
                    self:close()
                end
              end
            end
            local gotoMenu=GetButtonItem6("newUI_btn1.png",onClickGoto,getlocal("activity_heartOfIron_goto"),G_getLS(20,16)/0.75)
            gotoMenu:setEnabled(clickable)
            gotoMenu:setScale(0.75)
            local gotoBtn=CCMenu:createWithItem(gotoMenu)
            gotoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
            gotoBtn:setPosition(ccp(cellWidth-75,cellHeight/2+minH))
            cell:addChild(gotoBtn,6)
            gotoMenu:setTag(idx+1)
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

--得到显示图标信息
function powerGuideSmallDialog:getShowIcon(itemIndex,onClickIcon,itemData)
    local percent = itemData[1]
    local downData = itemData[3]
    local picStr,addBg,icon
    local upStr,downStr
    local clickable
    if self.classIndex == powerGuideVoApi.CLASS_player then
        if itemIndex == 1 then--统率等级
            picStr = "item_shuji_04.png"
            upStr=getlocal("powerGuide_leaderPercent",{""})
            downStr=getlocal("powerGuide_leftLeader",{bagVoApi:getItemNumId(20)})
        elseif itemIndex == 2 then--技能等级
            picStr = "item_xunzhang_02.png"
            upStr=getlocal("powerGuide_skillPercent",{""})
            downStr=getlocal("powerGuide_leftSkill",{bagVoApi:getItemNumId(19)})
        elseif itemIndex == 3 then
            picStr = "Icon_ke_yan_zhong_xin.png"
            upStr=getlocal("powerGuide_techPercent",{""})
        elseif itemIndex == 4 then
            picStr = "alliance_icon.png"
            upStr=getlocal("powerGuide_allianceSkillPercent",{""})
            if(base.isAllianceOpen~=true)then
                upStr=getlocal("alliance_notOpen")
            end
        elseif itemIndex == 5 then
            upStr=getlocal("powerGuide_produceTankPowerPercent",{""})
        elseif itemIndex == 6 then
            picStr = "Icon_tan_ke_gong_chang.png"
            upStr=getlocal("powerGuide_tankNumPercent",{""})
        elseif itemIndex == 7 then
             picStr = "player_boom.png"
             addBg = "blueBg.png"
             upStr=getlocal("powerGuide_up1_7")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_armor then
        if itemIndex == 1 then--海兵方阵品质
            picStr = "armorMatrix_1.png"
            upStr = getlocal("powerGuide_up2_1")
			if armorMatrixVoApi:checkArmorShopOpen()==true then
            	addBg = "orangeBg.png"
			else
				addBg = "purpleBg.png"
			end
        elseif itemIndex == 2 then--海兵方阵强化等级
            picStr = "armorMatrix_3.png"
            upStr = getlocal("accessory_lv",{""})
            addBg = "blueBg.png"
        end

    elseif self.classIndex == powerGuideVoApi.CLASS_accessory then
        if itemIndex == 1 then
            if(base.ifAccessoryOpen~=1)then
                icon=GetBgIcon("mainBtnAccessory.png",onClickIcon,nil,80,100)
                downStr=""
            else
                icon=accessoryVoApi:getFragmentIcon("f0",80,100,onClickIcon)
                upStr=getlocal("powerGuide_accessoryQualityPercent",{""})
                -- local unEquipedNum=powerGuideVoApi:getUnEquipedPurpleAccessoryNum()
                downStr=getlocal("powerGuide_accessoryQualityDesc",downData)
            end

        elseif itemIndex == 2 then
            local vo=powerGuideVoApi:getMinUpgradeAccessory()
            if(vo)then
                icon=accessoryVoApi:getAccessoryIcon(vo.type,80,100,onClickIcon)
            else
                icon=GetBgIcon("mainBtnAccessory.png",onClickIcon,nil,80,100)
            end
            upStr=getlocal("accessory_lv",{""})
            local canUpgrade=powerGuideVoApi:checkCanUpgrade()
            clickable = false
            if(canUpgrade==0)then
                downStr=getlocal("powerGuide_accessoryUpgradeDesc")
                clickable=true
            elseif(canUpgrade==2)then
                downStr=getlocal("resourcelimit")
                clickable=true
            elseif(canUpgrade==false)then
                downStr=getlocal("powerGuide_accessoryUpgradeDesc2")
                clickable=false
            end
            if(base.ifAccessoryOpen~=1)then
                downStr=""
                clickable=false
            end
        elseif itemIndex == 3 then
            local vo=powerGuideVoApi:getMinSmeltAccessory()
            if(vo)then
                icon=accessoryVoApi:getAccessoryIcon(vo.type,80,100,onClickIcon)
            else
                icon=GetBgIcon("mainBtnAccessory.png",onClickIcon,nil,80,100)
            end
            upStr=getlocal("accessory_rank",{""})

            local canSmelt=powerGuideVoApi:checkCanSmelt()
            clickable = false
            if(canSmelt==0)then
                downStr=getlocal("powerGuide_accessorySmeltDesc")
                clickable=true
            elseif(canSmelt==false)then
                downStr=getlocal("powerGuide_accessorySmeltDesc2")
                clickable=false
            elseif(canSmelt>=20 and canSmelt<30)then
                downStr=getlocal("powerGuide_accessorySmeltDesc3")
                clickable=true
            end
            if(base.ifAccessoryOpen~=1)then
                downStr=""
                clickable=false
            end
        elseif itemIndex == 4 then
            icon=GetBgIcon("mainBtnAccessory.png",onClickIcon,nil,80,100)
            upStr = getlocal("powerGuide_up3_4")
            if percent < 1  then
                clickable = true
                downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
            else
                clickable = false
                downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
            end
        end
        if(base.ifAccessoryOpen~=1)then
            upStr=getlocal("alliance_notOpen")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_hero then
        picStr = "hero_icon_1.png"
        addBg = "Icon_BG.png"
        if itemIndex == 1 then
            addBg = "orangeBg.png"
            local bestHeroId = powerGuideVoApi:getMaxQualityHero()
            if bestHeroId then
                picStr = heroListCfg[bestHeroId]["heroIcon"]
            end
        elseif itemIndex == 3 then
            local bestHeroId = powerGuideVoApi:getMaxQualityHero()
            if bestHeroId then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroSkillsImage.plist")
                local sId = heroListCfg[bestHeroId]["skills"][1][1]
                local cfg = heroSkillCfg[sId]
                if cfg then
                    picStr= cfg.icon
                end
                addBg = nil
            end
        elseif itemIndex == 4 then
            picStr = "heroEquipLabIcon.png"
            addBg = nil
        elseif itemIndex == 5 then
            picStr = "adj_main_icon.png"
            addBg = "blueBg.png"
        end
        
        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_alienweapon then
        local showId = itemData[4]
        if showId then
            local cfg = alienWeaponVoApi:getWeaponCfgById(showId)
            picStr = "alienWeapon_"..showId..".png"
            addBg = alienWeaponVoApi:getWeaponIconBg(cfg.color)
        else
            picStr = "alienWeapon_icon_main.png"
        end
        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_alientech then
        if(itemIndex==1)then--常规军舰
            picStr = "TankLv5.png"
            upStr = getlocal("alien_tech_common_tank")..":"
        elseif(itemIndex==2)then--特战军舰
            picStr = "wukelanLv3.png"
            upStr = getlocal("alien_tech_special_tank")..":"
        end
        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_1_0",downData)
        else
            clickable = false
            local typeStr
            if itemIndex == 1 then
                typeStr = getlocal("alien_tech_common_tank") 
            elseif itemIndex == 2 then
                typeStr = getlocal("alien_tech_special_tank")
            end
            downStr = getlocal("powerGuide_down"..self.classIndex.."_1_1",{typeStr})
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_superequip then
        if(itemIndex==1)then--战斗类装备品质
            picStr = "superEquip_icon_e53.png"
        elseif(itemIndex==2)then--战斗类装备等级
            picStr = "superEquip_icon_e63.png"
        elseif(itemIndex==3)then--战斗类装备等级
            picStr = "redEquip_riseStar5.png"
        end
        if redEquipVoApi:isOpen()==true then
            addBg = "redBg.png"
        else
            addBg = "orangeBg.png" 
        end

        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_plane then
        if(itemIndex==1)then--战斗类装备品质
            picStr = "plane_skill_icon_s10.png"
            addBg = "equipBg_orange.png"
        elseif(itemIndex==2)then--战斗类装备等级
            picStr = "plane_skill_icon_s5.png"
            addBg = "equipBg_purple.png"
        elseif itemIndex == 3 then--过载零件
            picStr = "plane_OL_part_c1.png"
            addBg = "blueBg.png"
        elseif itemIndex == 4 then--过载装置
            picStr = "plane_OL_device_enterIcon.png"
            addBg = "blueBg.png"
        end

        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_tender then 
        if(itemIndex==1)then--战斗类装备品质
            picStr = "tender_exp_icon.png"
            addBg = "blueBg.png"
        elseif(itemIndex==2)then--战斗类装备等级
            picStr = "tender_prop_icon_x1.png"
            addBg = "blueBg.png"
        elseif(itemIndex==3)then--补给舰科技
            picStr = "tenderTech_enter_icon.png"
            addBg = "blueBg.png"
        end

        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0")
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_medal then
        picStr = "medal_systemIcon.png"
        addBg = "blueBg.png"

        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0")
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_alienArms then 
        if(itemIndex==1)then--战斗类装备品质
            picStr = "alienArms_mainIcon13.png"
            addBg = "blueBg.png"
        elseif(itemIndex==2)then--战斗类装备等级
            picStr = "alienArms_mainIcon23.png"
            addBg = "blueBg.png"
        elseif(itemIndex==3)then--战斗类装备等级
            picStr = "alienArms_mainIcon33.png"
            addBg = "blueBg.png"
        elseif(itemIndex==4)then--战斗类装备等级
            picStr = "alienArms_branchIcon_s1.png"
            addBg = "blueBg.png"
        end
        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0")
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_tactical then
        if(itemIndex==3)then--芯片品质
            picStr = "tactical_chip1_1.png"
            addBg = "blueBg.png"
        elseif(itemIndex==4 or itemIndex==5)then--芯片品质
            picStr = "zjtz_power_cion1.png"
        elseif(itemIndex==6)then--芯片品质
            picStr = "zjtz_power_cion2.png"
        else
            picStr = "tactical_pos1.png"
            addBg = "blueBg.png"
        end  

        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0")
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_ai then
        picStr = "power_guide_ai_"..itemIndex..".png"
        addBg = "blueBg.png"

        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0", downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_eliteShip then -- 精英战舰
        if(itemIndex==1)then
            picStr = buildingCfg[eliteShipVoApi:getBuildType()].icon
            addBg = nil
        else
            picStr = "battle_result_star.png"
            addBg = "blueBg.png"
        end  

        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_armyUniform then -- 军装
        if(itemIndex==1)then
            picStr = "aum_icon_1_2.png"
            addBg = "orangeBg.png"
        elseif(itemIndex==2)then
            picStr = "aum_icon_1_5.png"
            addBg = "blueBg.png"
        elseif(itemIndex==3)then
            picStr = "aum_icon_4_1.png"
            addBg = "blueBg.png"
        elseif(itemIndex==5)then
            picStr = "auTechPowerGuide_icon.png"
            addBg = "blueBg.png"
        else
            picStr = "aum_icon_4_6.png"
            addBg = "blueBg.png"
        end  

        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_coordination then -- 协同指挥
        if(itemIndex==1)then--战争塑像星级
            picStr = "coordination_gIcon1.png"
            addBg = "blueBg.png"
        elseif(itemIndex==2)then--协同中心等级
            picStr = "coordination_gIcon2.png"
            addBg = "blueBg.png"
        elseif(itemIndex==3)then--协同中心格子等级
            picStr = "coordination_gIcon3.png"
            addBg = "blueBg.png"
        end
        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_mecha then -- 灭世机甲
        picStr = "powerGuid_mecha_classIcon"..itemIndex..".png"
        addBg = "blueBg.png"
        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_strategy then -- 战略中心
        picStr = "powerGuid_strategy_classIcon"..itemIndex..".png"
        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_shipformation then -- 舰队编制
        picStr = "powerGuid_sf_classIcon"..itemIndex..".png"
        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_dockRefit then
        picStr = "powerGuid_dock_classIcon"..itemIndex..".png"
        if itemIndex == 1 then
            addBg = "orangeBg.png"
        else
            addBg = "blueBg.png"
        end
        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_shipArc then
        picStr = "powerGuid_sa_classIcon"..itemIndex..".png"
        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_spy then
        picStr = itemIndex == 1 and "other_pIcon_spy_s1.png" or "other_pIcon_spy_t3.png"
        addBg = "blueBg.png"
        if percent < 1  then
            clickable = true
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_0",downData)
        else
            clickable = false
            downStr = getlocal("powerGuide_down"..self.classIndex.."_"..itemIndex.."_1")
        end
    end

    if upStr == nil then
        upStr = getlocal("powerGuide_up"..self.classIndex.."_"..itemIndex)
    end

    return upStr,downStr,icon,picStr,addBg,clickable
end


function powerGuideSmallDialog:showCellTip(id)
    local str
    local param
    if self.classIndex == powerGuideVoApi.CLASS_player then
        if id < 5 then
            str=getlocal("powerGuide_tip"..id)
        elseif id < 7 then
            str=getlocal("powerGuide_tip"..(id + 3))
        else
            str=getlocal("powerGuide_tip1_7")
        end
    elseif self.classIndex == powerGuideVoApi.CLASS_accessory then
        if(id==1)then
            local maxQuality = accessoryVoApi:getMaxQuality()
            if(maxQuality==3)then
                param=getlocal("accessory_purpleQuality")
            elseif(maxQuality==4)then
                param=getlocal("accessory_orangeQuality")
            elseif maxQuality == 5 then
                param=getlocal("accessory_redQuality")
            elseif maxQuality == 6 then
                param=getlocal("accessory_colorfulQuality")
            end
            str=getlocal("powerGuide_tip7",{param})
        elseif id == 2 then
            str=getlocal("powerGuide_tip5")
        elseif id == 3 then
            str=getlocal("powerGuide_tip6")
        else
            str = getlocal("powerGuide_tip"..self.classIndex.."_"..id)
            end
    elseif self.classIndex == powerGuideVoApi.CLASS_alientech then
        local typeStr
        if id == 1 then
            typeStr = getlocal("alien_tech_common_tank") 
        elseif id == 2 then
            typeStr = getlocal("alien_tech_special_tank")
        end
        str = getlocal("powerGuide_tip6_1",{typeStr})
    else
        str = getlocal("powerGuide_tip"..self.classIndex.."_"..id)
    end
    PlayEffect(audioCfg.mouseClick)
    local tabStr={}
    local tabColor ={}
    local td=smallDialog:new()
    tabStr = {"\n",str,"\n"}
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,{nil,G_ColorYellow,nil})
    sceneGame:addChild(dialog,self.layerNum+1)
end


function powerGuideSmallDialog:dispose()
    if self.isRemovePlist == nil then
        if self.classIndex == powerGuideVoApi.CLASS_hero then
            if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
                CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ar/hero_icon_ar.plist")
                CCTextureCache:sharedTextureCache():removeTextureForKey("ar/hero_icon_ar.png")
            end
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons1.plist")--英雄头像
            CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroIcons1.png")

            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons2.plist")--英雄头像
            CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroIcons2.png")
        elseif self.classIndex == powerGuideVoApi.CLASS_accessory then
        elseif self.classIndex == powerGuideVoApi.CLASS_alienweapon then--异星武器
            CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienWeapon/alienWeaponImage1.plist")
            CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienWeapon/alienWeaponImage1.pvr.ccz")
        end
    else
        self.isRemovePlist = nil
    end

    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end

    self.bgSize = nil
    self.layerNum = nil
    self.classIndex = nil
    self.classData = nil
    self.callBack = nil
    self.tv = nil

    self = nil
end

