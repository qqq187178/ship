heroEquipDialogTab2={}
function heroEquipDialogTab2:new(selectHeroIdx,heroVoList,callback,selectEquipIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.heroVo=nil                      --当前选择的将领
    self.selectedEquipSp=nil                --选中的武器sp
    self.equipInfoBgSp=nil
    self.selectHeroIdx=selectHeroIdx        --当前选择的将领索引
    self.heroVoList=heroVoList              --所有的将领vo数组
    self.containerSp=nil
    self.callback=callback
    self.selectEquipIdx=selectEquipIdx or 1

    return nc
end


function heroEquipDialogTab2:init(layerNum)
    self.layerNum=layerNum
    self.bgLayer=CCLayer:create()
    self.heroVo=self.heroVoList[self.selectHeroIdx]
    self:switchHero()
    return self.bgLayer
end

function heroEquipDialogTab2:switchHero(selectHeroIdx, selectEquipIdx)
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
    self.containerSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height))
    self.containerSp:setAnchorPoint(ccp(0.5,0.5))
    self.containerSp:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.containerSp)

    self:initTop()
    self:initEquipIcon(nil,nil,true)
end

function heroEquipDialogTab2:initTop()
    local hid = self.heroVo.hid
    local productOrder = self.heroVo.productOrder

    local bkgSy=G_SH-300
    local heroBkg=heroVoApi:getHeroIcon2(hid, productOrder, self.containerSp)
    heroBkg:setAnchorPoint(ccp(0.5,0.5))
    heroBkg:setPosition(G_SW*0.5, bkgSy)

    local fightValue=heroEquipVoApi:getEquipFight(hid,productOrder)
    self.equipFightLb=G_addLb(self.containerSp, ccp(G_SW*0.5, bkgSy-G_getH(heroBkg)*0.5-35), getlocal("equipFight")..fightValue, G_getLS(22,18), {anchorCcp=ccp(0.5,0.5)})

    local function leftPageHandler()
        if self.isPlaying==true then
            return
        end
        if self.selectHeroIdx and self.selectHeroIdx<=1 then
            self.selectHeroIdx=SizeOfTable(self.heroVoList)
        else
            self.selectHeroIdx=self.selectHeroIdx-1
        end
        self:switchHero(self.selectHeroIdx)
    end
    local leftArrowSp=G_addSp(self.containerSp, ccp(160, bkgSy), "hero_equip_arrow.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=4, callFun=leftPageHandler, childNum=8})
    E_addEff2(leftArrowSp)

    local function rightPageHandler()
        if self.isPlaying==true then
            return
        end
        if self.selectHeroIdx and self.selectHeroIdx>=SizeOfTable(self.heroVoList) then
            self.selectHeroIdx=1
        else
            self.selectHeroIdx=self.selectHeroIdx+1
        end
        self:switchHero(self.selectHeroIdx)
    end
    local rightArrowSp=G_addSp(self.containerSp, ccp(G_SW-160, bkgSy), "hero_equip_arrow.png", {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=4, callFun=rightPageHandler, childNum=8})
    E_addEff2(rightArrowSp, true)
end

function heroEquipDialogTab2:initEquipIcon(showselectHeroIdx,eid,isInit)
    -- 6个装备区域
    local function inputHandler(hd,fn,idx)
        if self.isPlaying==true then
            return
        end
       if self and self.selectedEquipSp and self["equipBgSp"..(idx-100)] then
            if self.selectedEquipSp then
                self.selectedEquipSp:setVisible(false)
            end
            self.selectedEquipSp = tolua.cast(self["equipBgSp"..(idx-100)]:getChildByTag(10),"CCSprite")
            if self.selectedEquipSp then
                self.selectedEquipSp:setVisible(true)
            end
            self:showEquipInfo(self.heroVo.hid,idx-100)
            self.selectEquipIdx=idx-100
            print("abc..2...", self.selectEquipIdx)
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
                self.selectedEquipSp:setVisible(true)--初始化时要初始化详细信息
            end
            self:showEquipInfo(self.heroVo.hid,i)
        elseif showselectHeroIdx == i then 
            self.selectedEquipSp = tolua.cast(equipIcon:getChildByTag(10),"CCSprite")
            if self.selectedEquipSp then
                self.selectedEquipSp:setVisible(true)--强化或精工后按需刷新显示信息
            end
        end
    end
end

-- idx装备索引，isCommonEquip是否为普通装备，isCommonUpgrade是否为普通强化
function heroEquipDialogTab2:showEquipInfo(hid,idx)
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

    local attList2,ifMaxLv=heroEquipVoApi:getAttList(self.heroVo.hid,eid,1,self.heroVo.productOrder)
    
    local iconSize = CCSizeMake(100,100)
    local titleBgY = 0
    if ifMaxLv==true then
        local lv,maxLv = heroEquipVoApi:getUpLevelByEidAndIndex(self.heroVo.hid,eid)
        local awakenLv=heroEquipVoApi:getAwakenLevelByEidAndIndex(self.heroVo.hid,eid)
        local awakenMaxLv=heroEquipVoApi:getAwakenMaxLevel(self.heroVo.hid,eid)
        
        self.equipBgSp = heroEquipVoApi:getEquipIcon(self.heroVo.hid,CCSizeMake(100,100),eid,function()end,nil,self.heroVo.productOrder,nil,nil,true) 
        self.equipBgSp:setAnchorPoint(ccp(0.5,1))
        self.equipBgSp:setPosition(ccp(180,temH-G_is5x(40, 0)))
        self.equipInfoBgSp:addChild(self.equipBgSp,2)

        for i=1,awakenMaxLv do
            local starSp
            if i<=awakenLv then
                starSp=CCSprite:createWithSpriteFrameName("StarIcon.png") 
            else
                starSp=CCSprite:createWithSpriteFrameName("gameoverstar_black.png") 
            end
            starSp:setScale(24/starSp:getContentSize().width)   
            starSp:setPosition(ccp(130+(i-1)*25,temH-equipIconY-G_getH(self.equipBgSp)-25))
            self.equipInfoBgSp:addChild(starSp)
        end

        local equipNameLb = GetTTFLabelWrap(heroEquipVoApi:getEquipName(self.heroVo.hid,eid),G_t11,CCSize(400, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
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
        
        if attList and SizeOfTable(attList)>0 then
            local index = 0
            for k,v in pairs(attList) do
                local propertyStr = v["lb"][1]..":+"..v.value
                -- if k~="first" then
                if v["key"]~="first" then    
                    propertyStr = v["lb"][1]..":+"..(v.value).."%"
                end
                self["equipPropertyLb"..index] = GetTTFLabelWrap(propertyStr,G_t11,CCSize(400, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                local py1 = self.equipLevelLb:getPositionY()-self.equipLevelLb:getContentSize().height/2-(self["equipPropertyLb"..index]:getContentSize().height+5)*index-5
                self["equipPropertyLb"..index]:setAnchorPoint(ccp(0,1))
                self["equipPropertyLb"..index]:setPosition(ccp(equipNameLb:getPositionX(),py1))
                self.equipInfoBgSp:addChild(self["equipPropertyLb"..index])  
                index=index+1  
                titleBgY=py1-35-lineY
            end
        end
    else
        local function clickIconHandler( ... )
            -- body
        end
        local equipIconSp1 = heroEquipVoApi:getEquipIcon(hid,iconSize,eid,clickIconHandler,nil,self.heroVo.productOrder)    
        equipIconSp1:setAnchorPoint(ccp(0.5,1))
        equipIconSp1:setPosition(ccp(150,temH-G_is5x(40, 0)))
        self.equipInfoBgSp:addChild(equipIconSp1)

        local equipIconSp2 = heroEquipVoApi:getEquipIcon(hid,iconSize,eid,clickIconHandler,1,self.heroVo.productOrder)    
        equipIconSp2:setAnchorPoint(ccp(0.5,1))
        equipIconSp2:setPosition(ccp(self.equipInfoBgSp:getContentSize().width-150,temH-G_is5x(40, 0)))
        self.equipInfoBgSp:addChild(equipIconSp2)

        local posY = temH-equipIconY-equipIconSp2:getContentSize().height/2-10
        G_addSp(self.equipInfoBgSp, ccp(G_SW*0.5, posY), "hero_arrow.png", {anchorCcp=ccp(0.5,0.5)})

        local attList1=heroEquipVoApi:getAttList(self.heroVo.hid,eid,nil,self.heroVo.productOrder)
        
        if attList1 and SizeOfTable(attList1)>0 then
            local index = 0
            for k,v in pairs(attList1) do

                local equipAttrNameLb1=GetTTFLabel(v["lb"][1]..":",G_t11)
                local py1 = equipIconSp1:getPositionY()-equipIconSp1:getContentSize().height-(equipAttrNameLb1:getContentSize().height+5)*index
                equipAttrNameLb1:setAnchorPoint(ccp(1,1));
                self.equipInfoBgSp:addChild(equipAttrNameLb1)
                local propertyStr = "+"..v.value
                -- if k~="first" then
                if v["key"]~="first" then    
                    propertyStr = "+"..(v.value).."%"
                end
                local equipAttrNumLb1=GetTTFLabel(propertyStr,G_t11)
                equipAttrNumLb1:setAnchorPoint(ccp(0,1));
                self.equipInfoBgSp:addChild(equipAttrNumLb1)
                -- equipAttrNumLb1:setColor(G_ColorGreen)
                index=index+1  

                local temW = equipAttrNameLb1:getContentSize().width-equipAttrNumLb1:getContentSize().width
                equipAttrNameLb1:setPosition(ccp(equipIconSp1:getPositionX()+temW/2,py1))
                equipAttrNumLb1:setPosition(ccp(equipIconSp1:getPositionX()+temW/2,py1))


            end
        end

        
        if attList2 and SizeOfTable(attList2)>0 then
            local index = 0
            for k,v in pairs(attList2) do

                local equipAttrNameLb1=GetTTFLabel(v["lb"][1]..":",G_t11)
                local py1 = equipIconSp1:getPositionY()-equipIconSp1:getContentSize().height-(equipAttrNameLb1:getContentSize().height+5)*index
                equipAttrNameLb1:setAnchorPoint(ccp(1,1));
                self.equipInfoBgSp:addChild(equipAttrNameLb1)
                local propertyStr = "+"..v.value
                -- if k~="first" then
                if v["key"]~="first" then    
                    propertyStr = "+"..(v.value).."%"
                end
                local equipAttrNumLb1=GetTTFLabel(propertyStr,G_t13)
                equipAttrNumLb1:setAnchorPoint(ccp(0,1));
                self.equipInfoBgSp:addChild(equipAttrNumLb1)
                -- equipAttrNumLb1:setColor(G_ColorGreen)
                index=index+1  

                local temW = equipAttrNameLb1:getContentSize().width-equipAttrNumLb1:getContentSize().width
                equipAttrNameLb1:setPosition(ccp(equipIconSp2:getPositionX()+temW/2,py1))
                equipAttrNumLb1:setPosition(ccp(equipIconSp2:getPositionX()+temW/2,py1))
                titleBgY=py1-33-lineY
            end
        end
    end
    
    local titleBg=G_addScale9Sp(self.equipInfoBgSp, ccp(0, titleBgY), "hero_info_bkg1.png", CCRect(10, 15, 1, 1), CCSizeMake(G_SW-10, 190+btnAddy*0.4), {anchorCcp=ccp(0, 1), childNum=1})

    local subTitleStr
    local skillOldNameStr = ""
    local skillNameStr = ""
    local skillDesStr 
    local awakenLv = heroEquipVoApi:getAwakenLevelByEidAndIndex(self.heroVo.hid,eid)
    local skillList=heroEquipVoApi:getSkillList(self.heroVo.hid,eid)
    local skillTitleColor = nil
    local skillDescColor = nil
    local skillExtraDescColor = nil
    local skillDesStrExtra = nil
    if awakenLv==0 then
        if skillList==nil then--尚未觉醒    其他装备
            subTitleStr=getlocal("equip_skill_2")
            skillDesStr=getlocal("equip_skill_desc_2")
            skillTitleColor=G_ColorGreen
        else                  --尚未觉醒    【武器】带技能
            for k,v in pairs(skillList) do
                subTitleStr=getlocal("equip_skill_1")
                local lvStr,value,isMax,skillLevel=heroVoApi:getHeroSkillLvAndValue(self.heroVo.hid,k,self.heroVo.productOrder,false,v)
                skillOldNameStr=getlocal(heroSkillCfg[k].name)
                skillNameStr=getlocal(heroSkillCfg[v].name)

                local attName1,attValue1 = heroVoApi:getSkillAttNameAndValue(k, skillLevel, true)
                local attName2,attValue2 = heroVoApi:getSkillAttNameAndValue(v, skillLevel, true)

                if type(attName1) == "table" then
                    local skillDescTmpStr = ""
                    for k, v in pairs(attName1) do
                        skillDescTmpStr = skillDescTmpStr .. getlocal("equip_skill_desc_51",{v, attValue1[k], attValue2[k]})
                        if #attName1 ~= k then
                            skillDescTmpStr = skillDescTmpStr .. getlocal("alliance_join_condition_and")
                        end
                    end
                    skillDesStr = getlocal("equip_skill_desc_5",{skillOldNameStr..G_LV()..skillLevel,skillNameStr..G_LV()..skillLevel}) .. skillDescTmpStr
                else
                    skillDesStr=getlocal("equip_skill_desc_1",{skillOldNameStr..G_LV()..skillLevel,skillNameStr..G_LV()..skillLevel,attValue1,attValue2})
                end
                skillDesStrExtra = getlocal("equip_skill_desc_4",{skillNameStr})
            end
            -- skillDesStr=getlocal("equip_skill_desc_1")
            skillTitleColor=G_ColorBlue
            skillDescColor=G_ColorWhite
            skillExtraDescColor=G_ColorGreen
        end
    else
        if skillList==nil then--已觉醒 其他装备
            subTitleStr=getlocal("equip_skill_2")
            skillDesStr=getlocal("equip_skill_desc_2")
            skillTitleColor=G_ColorGreen
        else                  --已觉醒 【武器】带技能
            for k,v in pairs(skillList) do
                local lvStr,value,isMax,skillLevel=heroVoApi:getHeroSkillLvAndValue(self.heroVo.hid,v,self.heroVo.productOrder,true,k)
                skillNameStr=getlocal(heroSkillCfg[v].name)
                skillDesStr=getlocal("equip_skill_desc_4",{skillNameStr})
                skillDesStrExtra = getlocal("equip_skill_desc_3")
            end
            
            subTitleStr=getlocal("equip_awaken_title")
            -- skillDesStr=getlocal("equip_skill_desc_1")
            skillTitleColor=G_ColorYellowPro
            skillDescColor=G_ColorWhite
            skillExtraDescColor=G_ColorGreen
        end
    end
    
    local subTitleLb = GetTTFLabelWrap(subTitleStr,G_t4,CCSize(self.equipInfoBgSp:getContentSize().width-60, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    subTitleLb:setAnchorPoint(ccp(0.5,0.5))
    subTitleLb:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2,titleBg:getPositionY()-20))
    self.equipInfoBgSp:addChild(subTitleLb,3)

    local posTb=ccp(10, titleBg:getPositionY()-titleBg:getContentSize().height+10)
    local skillDesTb=(skillDesStr or "").."\n"..(skillDesStrExtra or "")
    local desTv,desLabel = G_LabelTableView(CCSizeMake(G_SW-20,130),skillDesTb,G_t5,kCCTextAlignmentCenter)
    self.equipInfoBgSp:addChild(desTv,3)
    desTv:setPosition(posTb)
    desTv:setAnchorPoint(ccp(0,0.5))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    -- desTv:setMaxDisToBottomOrTop(80)

    if ifMaxLv==true then
        local maxLvLb = GetTTFLabelWrap(getlocal("equip_maxLv2"),G_t5,CCSize(self.equipInfoBgSp:getContentSize().width-40, 0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        maxLvLb:setAnchorPoint(ccp(0.5,0.5))
        maxLvLb:setPosition(ccp(self.equipInfoBgSp:getContentSize().width/2,120))
        self.equipInfoBgSp:addChild(maxLvLb,3)
        maxLvLb:setColor(G_ColorYellowPro)
        return
    end

    -- 觉醒消耗的道具
    local costProp = heroEquipVoApi:getAwakenCostProp(self.heroVo.hid,eid)
    if costProp==nil then
        return
    end
    local ifCanAwaken = true
    local ix=50
    local iy=G_is5x(125, 80)
    local award = FormatItem(costProp)
    local propNum = SizeOfTable(award)
    local posTb=propNum==1 and {ccp(G_SW*0.5-ix, iy)} or {ccp(G_SW*0.4-ix, iy), ccp(G_SW*0.6-ix, iy)}
    for i=1,propNum do
        local item = award[i]
        local curNum = bagVoApi:getItemNumId(item.id)
        local needNum = item.num
        local isShowInfo = true
        if curNum<needNum then
            isShowInfo = false
        end
        local function showInfoHandler()
            if curNum<needNum then
                local function callback2()
                    --刷新当前将领装备页面
                    self.heroVo=self.heroVoList[self.selectHeroIdx]
                    self:switchHero(self.selectHeroIdx)

                    if self and self.selectedEquipSp and self["equipBgSp"..idx] then
                        local newX = self["equipBgSp"..idx]:getPositionX()
                        local newY = self["equipBgSp"..idx]:getPositionY()
                        self.selectedEquipSp:setPosition(ccp(newX,newY))
                        self:showEquipInfo(self.heroVo.hid,idx)
                    end
                end
                local challangeList,rtype=heroEquipVoApi:getPropChannelList(item.id)
                smallDialog:showHeroEquipPropJumpDialog(item,curNum,needNum,challangeList,rtype,self.layerNum+1,callback2)
            end
        end
        local icon = G_getItemIcon(item,30,isShowInfo,self.layerNum+1,function()end)
        icon:setAnchorPoint(ccp(0,0.5))
        icon:setPosition(posTb[i])
        icon:setTouchPriority(-(self.layerNum-1)*20-4)
        self.equipInfoBgSp:addChild(icon,1)

        local fColor= curNum>=needNum and G_ColorEquipGreen or G_ColorRed
        local lb=G_addLb(self.containerSp, ccp(posTb[i].x+38, iy), curNum.."/"..needNum, 20, {anchorCcp=ccp(0,0.5), fColor=fColor})
        
        if curNum<needNum then
            ifCanAwaken=false
            G_addSp(self.containerSp, ccp(G_getPx(lb)+G_getW(lb)+3, iy), "newUI_plusBtn.png", {anchorCcp=ccp(0,0.5), layerNum=self.layerNum, touchNum=4, callFun=showInfoHandler})
        end
        
    end
    local function touchCallback2(tag,object)
        if ifCanAwaken==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("noenough_prop1"),28)
            return
        end
       
        local function awakenHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.equip then
                    heroEquipVoApi:formatData(sData.data.equip)
                    self:showEquipInfo(self.heroVo.hid,idx)
                    self:initEquipIcon(idx,eid)
                    local titleStr = getlocal("equip_awaken_success")
                    smallDialog:showHeroEquipUpgradeDialog(self.heroVo.hid,eid,self.heroVo.productOrder,titleStr,self.layerNum+1)
                    if self and self.equipFightLb then
                        local fightValue=heroEquipVoApi:getEquipFight(self.heroVo.hid,self.heroVo.productOrder)
                        self.equipFightLb:setString(getlocal("equipFight")..fightValue)
                    end
                end
            end
        end
        socketHelper:equipAwaken(self.heroVo.hid,eid,awakenHandler)
    end
    local upgradeBtn= GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",touchCallback2,2,getlocal("awaken"),25)
    local btnMenu = CCMenu:create()
    btnMenu:addChild(upgradeBtn)
    btnMenu:alignItemsHorizontallyWithPadding(50)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.equipInfoBgSp:addChild(btnMenu)
    btnMenu:setPosition(G_SW*0.5, G_is5x(80, G_is5x(100, 30)))
end


function heroEquipDialogTab2:tick()

end

function heroEquipDialogTab2:dispose()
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
    self.heroVo=nil                      --当前选择的将领
    self.selectedEquipSp=nil                --选中的武器sp
    self.selectHeroIdx=nil        --当前选择的将领索引
    self.heroVoList=nil              --所有的将领vo数组
    self.containerSp=nil
    self.callback=nil

end