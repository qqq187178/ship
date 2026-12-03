selectEquipDialog={}

function selectEquipDialog:new()
    local nc={
      bgLayer=nil,             --背景sprite
      dialogLayer,         --对话框层
      closeBtn,
      tv,
      mylayerNum,
      isMoved,
      cellHeight,
      hei, -- 一共需要显示几行
      topforbidSp, --顶端遮挡层
      bottomforbidSp, --底部遮挡层

      equipList, -- 当前品阶可以选择的所有装备 里面都是vo
      equipColor, -- 当前显示哪个品级的装备
      selectedEquipList, -- 已经选中的装备列表

      doType,--选择类型（默认1是为装备进阶选择装备,2 选择可还原装备和大师 3 选择可出战装备和大师）
      bType,--装备上阵所用
      selectedEquip,--已经选择的装备（当只能选择一个时使用）
    }
    setmetatable(nc,self)
    self.__index=self
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainImage2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/superEquip/superEquip_image_1.plist")
    return nc
end

-- color:品阶星级 1白色 2绿色 3蓝色 4紫色 5橙色 
-- layerNum:层数 
-- callBack:确定按钮回调
function selectEquipDialog:showSelectEquipDialog(color,layerNum,callBack,doType,bType)
    base:setWait()
    -- 需要显示几行
    self.hei = 0
    -- 回调方法
    self.selectCallBack = callBack
    -- 当前需要显示的品阶
    self.equipColor = color 
    self.doType = 1
    if doType then
        self.doType = doType
    end
    self.bType = bType
    self.selectedEquip = nil
    if self.doType == 1 then
        -- 当前可以选择的所有装备
        self.equipList = superEquipVoApi:getTempSelectList(color,true)
        self.selectedEquipList = {}
        if self.equipList~=nil then
            local count = 0
            local equipNum = 0
            for k,v in pairs(self.equipList) do
                equipNum = v.num>6 and 6 or v.num
                count = count + equipNum
            end
            self.hei = math.ceil(count/3)
        end
    else
        if self.doType == 2 then
            self.equipList = superEquipVoApi:getEquipListForRevert()
        elseif self.doType == 3 then
            self.equipList =  superEquipVoApi:getEquipListForBattle(self.bType)
        end

        if self.equipList~=nil and SizeOfTable(self.equipList) > 0 then
            self.hei = math.ceil(SizeOfTable(self.equipList)/3)
        end

    end
    self.mylayerNum=layerNum
    local td=selectEquipDialog:new()
    local dia=td:init(layerNum)
    sceneGame:addChild(dia,layerNum)
    base:cancleWait()
end


function selectEquipDialog:init(layerNum)
    self.dialogLayer=CCLayer:create()
    local tHeight=850
    --背景    
    local function touch()
    end

    self.bgLayer=LuaCCScale9Sprite:createWithSpriteFrameName("troops_panelBkg.png",CCRect(1,52,1,1),touch)
    self.bgLayer:setContentSize(CCSizeMake(640,tHeight));
    self.bgLayer:setTouchPriority((-(layerNum-1)*20-1))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:addChild(self.bgLayer,1)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    touchDialogBg:setOpacity(180)
    self.bgLayer:addChild(touchDialogBg,-1);
  
    local titleLb = GetTTFLabel(getlocal("superEquip_select"),22)
    titleLb:setAnchorPoint(ccp(0.5,0.5));
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2-10,self.bgLayer:getContentSize().height-23));
    self.bgLayer:addChild(titleLb,2);

    -- if SizeOfTable(self.equipList)<=0 then
    if self.hei == 0 then--不用上门的判断方式是因为equipList里可能有，但是他们的num = 0,实际上还是不能显示的
        local tipStr = ""
        if self.doType == 1 then
            tipStr = getlocal("superEquip_no_equip_prompt")
        else
            tipStr = getlocal("superEquip_no_equipForSelect")
        end
        local noEqiupLb = GetTTFLabelWrap(tipStr,G_t5,CCSize(self.bgLayer:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noEqiupLb:setAnchorPoint(ccp(0.5,0.5))
        noEqiupLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2+30))
        self.bgLayer:addChild(noEqiupLb,2)
    end

    --上面的取消按钮    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("troops_quit.png","troops_quit.png","troops_quit.png",close,nil,nil,nil);
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setPosition(0, 0)
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgLayer:getContentSize().width-closeBtnItem:getContentSize().width,self.bgLayer:getContentSize().height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)

    --拥有坦克的 tableView
    self:initTableView()

    if superEquipVoApi:checkIfMasterIsOpen() == true then
        self.tipLb = GetTTFLabelWrap(getlocal("superEquip_select_tip"),G_t4,CCSizeMake(self.bgLayer:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        self.tipLb:setAnchorPoint(ccp(0.5,1))
        self.tipLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-65-self.tvHeight-G_getLS(20,10)))
        self.bgLayer:addChild(self.tipLb)
    end

    local endPosY = self:initEquipSkillCell()

    -- 选择完成
    local function selectFinishFunc()
        self:selectFinishHandler()
    end
    local okBtnItem = GetButtonItem("newUI_btn5.png","newUI_btn5.png","newUI_btn5.png",selectFinishFunc,nil,getlocal("confirm"),22)
    okBtnItem:setAnchorPoint(ccp(0.5,0))
    -- okBtnItem:setScale(0.8)
    okBtnItem:setPosition(self.bgLayer:getContentSize().width/2,10)
    okBtn = CCMenu:createWithItem(okBtnItem)
    okBtn:setTouchPriority(-(layerNum-1)*20-6)
    okBtn:setPosition(ccp(0,0))
    self.bgLayer:addChild(okBtn,5)

    --以下代码处理上下遮挡层
    local function forbidClick()
        
    end
    local capInSet = CCRect(20, 20, 10, 10);
    self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.topforbidSp:setTouchPriority(-(layerNum-1)*20-5)
    self.topforbidSp:setAnchorPoint(ccp(0,0))

    self.bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
    self.bottomforbidSp:setTouchPriority(-(layerNum-1)*20-5)
    self.bottomforbidSp:setAnchorPoint(ccp(0,1))

    local tvX,tvY=self.tv:getPosition()
    local topY=tvY+self.tv:getViewSize().height
    local topHeight=tHeight-topY

    self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.topforbidSp:setPosition(0,self.bgLayer:getContentSize().height-55)
    self.bgLayer:addChild(self.topforbidSp)

    self.bottomforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.bottomforbidSp:setPosition(0,15+okBtnItem:getContentSize().height*0.8)
    if redEquipVoApi:techTreeOpen()==true then
        self.bottomforbidSp:setPosition(0,15+okBtnItem:getContentSize().height*0.8+150)
    end
    self.bgLayer:addChild(self.bottomforbidSp)
    self.topforbidSp:setVisible(false)
    self.bottomforbidSp:setVisible(false)
    --以上代码处理上下遮挡层
    
    return self.dialogLayer
end

--设置对话框里的tableView
function selectEquipDialog:initTableView()
    self.tvHeight = self.bgLayer:getContentSize().height-200
    if redEquipVoApi:techTreeOpen()==true then
        self.tvHeight = self.bgLayer:getContentSize().height-400
    end
    -- if superEquipVoApi:checkIfMasterIsOpen() == true then
    --     self.tvHeight = self.tvHeight - 40
    -- end
    self.cellHeight=self.tvHeight
    if self.hei*250 > self.cellHeight then
        self.cellHeight = self.hei * 250
    end

    local rect = CCRect(0, 0, 50, 50);
    local capInSet = CCRect(20, 20, 10, 10);
    local function cellClick(hd,fn,idx)
    end
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),cellClick)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30, self.tvHeight))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0,0))
    backSprie:setPosition(ccp(15,self.bgLayer:getContentSize().height-65-self.tvHeight))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.mylayerNum-1)*20-2)
    self.bgLayer:addChild(backSprie)

    local function callBack(...)
       return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,self.tvHeight-10),nil)
    self.tv:setTableViewTouchPriority(-(self.mylayerNum-1)*20-4)
    self.tv:setPosition(5,5)
    backSprie:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

end

-- 点击确定，完成选择装备
function selectEquipDialog:selectFinishHandler()
    if self.doType == 2 or self.doType == 3 then
        if self.selectedEquip and self.equipList[self.selectedEquip] then
            redEquipVoApi:setTmpEquipSkill(self.selectSkillId)
            self.selectCallBack(self.equipList[self.selectedEquip].id,self.selectSkillId)
        elseif self.selectSkillId then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("sequip_no_selectEquip"),30)
        end
        self:close()
    else
        local id
        local idx
        local retTb = {}
        -- 遍历所有选中的装备tag
        for k,v in pairs(self.selectedEquipList) do
            idx = math.floor(v/10) -- 在equipList中的key
            id = self.equipList[idx].id -- 取出装备id
            table.insert(retTb,id)
        end
        if SizeOfTable(retTb)>0 then
            self.selectCallBack(retTb)
        end
        self:close()
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function selectEquipDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_VisibleSizeWidth-40,self.cellHeight)
        return tmpSize
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
       
        local numX=0
        local numY=0
        if self.doType == 2 or self.doType == 3 then
            local function touch(a,b,tag)
                if self.tv:getIsScrolled()==true then
                    do return end
                end
                PlayEffect(audioCfg.mouseClick)
                if self.selectedEquip == tag then
                    do return end
                end

                if self.selectedEquip then
                    -- 移除打勾
                    local bgSp = tolua.cast(cell:getChildByTag(self.selectedEquip),"CCSprite")
                    local finishedSp =tolua.cast(bgSp:getChildByTag(1055),"CCSprite")
                    finishedSp:removeFromParentAndCleanup(true)
                    finishedSp = nil
                end

                self.selectedEquip = tag
                local bgSp = tolua.cast(cell:getChildByTag(tag),"CCSprite")
                -- 打勾           
                G_addSp(bgSp, G_getC(bgSp), "troops_itemSel.png", {anchorCcp=ccp(0.5,0.5), tag=1055, childNum=10})
            end
            if self.equipList~=nil then
                for k,v in pairs(self.equipList) do
                    local wid = 180    
                    local sx=20+wid/2+wid*numX+15*numX
                    local sy=self.cellHeight-210-20-numY*250
                    local bkgSp=G_addSp(cell, ccp(sx,sy), "troops_item1.png", {anchorCcp=ccp(0.5,0), tag=k, layerNum=self.mylayerNum, touchNum=2, callFun=touch})

                    local cw=G_getW(bkgSp)
                    local ch=G_getH(bkgSp)
                    local cx=cw*0.5

                    local pic = superEquipVoApi:getSuperEquipPicNameById(v.id)
                    local sprite=G_addSp(bkgSp, ccp(cx, ch*0.6), pic, {anchorCcp=ccp(0.5,0.5), scale=0.8})

                    
                    local nameStr = superEquipVoApi:getEquipName(v.id)
                    local soldiersLbName = GetTTFLabelWrap(nameStr,G_getLS(G_t5,16),CCSizeMake(wid+15,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    soldiersLbName:setAnchorPoint(ccp(0.5,1))
                    soldiersLbName:setPosition(cx, ch-15)
                    bkgSp:addChild(soldiersLbName,3)

                    local masterStrong = 0
                    local num = 0
                    if superEquipVoApi:checkIfIsMasterById(v.id) == true then
                        num = 1
                        local colorTb = v:getPosEquipColorTb()
                        if colorTb then
                            local max = superEquipVoApi:getSEMasterMaxPos()
                            local oneSpace = 17
                            local startX = sprite:getContentSize().width/2 - (oneSpace * max)/2
                            for i=1,max do
                              local equipColor = colorTb[i] or 0 --当前位置装配的装备的品质，如果没有就灰化
                              local cIcon=CCSprite:createWithSpriteFrameName("seMaster_posColor_"..equipColor..".png")
                              cIcon:setAnchorPoint(ccp(0.5,0))
                              cIcon:setPosition(ccp(startX + oneSpace/2,-5))
                              sprite:addChild(cIcon)
                              startX = startX + oneSpace
                            end
                        end

                        masterStrong = v:getSEMasterStrong()
                    else
                        num = v.num
                        local equipCfg = superEquipVoApi:getEquipCfgById(v.id)
                        if equipCfg then
                            if  equipCfg.color then
                                local color = superEquipVoApi:getEquipShowColorForName(equipCfg.color)
                                if color then
                                    soldiersLbName:setColor(color)
                                end
                            end
                            masterStrong = equipCfg.qiangdu
                        end
                    end

                    local numLb=GetTTFLabelWrap(getlocal("propInfoNum",{num}),G_getLS(G_t5,14),CCSizeMake(wid+15,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    numLb:setAnchorPoint(ccp(0.5,0))
                    numLb:setPosition(cx, 40)
                    bkgSp:addChild(numLb,4)
                    
                    local strongLb=GetTTFLabelWrap(getlocal("superEquip_infoStrong",{masterStrong}),G_getLS(G_t5,14),CCSizeMake(wid+15,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    strongLb:setAnchorPoint(ccp(0.5,1))
                    strongLb:setPosition(cx,40)
                    bkgSp:addChild(strongLb,5)

                    local function checkCallback()
                      if self.tv and self.tv:getIsScrolled()==true then
                        do return end
                      end
                      PlayEffect(audioCfg.mouseClick)
                      require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
                      local smallDialog=superEquipInfoDialog:new()
                      smallDialog:init(self.mylayerNum+1,v.id,4,nil,self,v)
                    end

                    G_addBtn(bkgSp, self.mylayerNum, ccp(cw*0.8,ch*0.7), "", "new_info_btn.png","new_info_btn_down.png", checkCallback, {scale=0.8, anchorCcp=ccp(0.5,0.5), touchNum=3, childNum=8})



                    numX=numX+1
                    if numX>2 then
                        numX=0
                        numY=numY+1
                    end
                end
            end
        else
            local function touch(tag)
                if self.tv and self.tv:getIsScrolled()==true then
                    do return end
                end
                PlayEffect(audioCfg.mouseClick)

                -- 选择装备
                local function selectFunc(targetTag)
                    -- 装备精灵变化透明度
                    local bgSp = tolua.cast(cell:getChildByTag(targetTag),"CCSprite")
                    bgSp:setOpacity(130)
                    local iconSp = tolua.cast(bgSp:getChildByTag(10901),"CCSprite")
                    iconSp:setOpacity(130)
                    -- 打勾
                    local finishedSp = CCSprite:createWithSpriteFrameName("superEquip_advance_check.png")
                    finishedSp:setPosition(ccp(bgSp:getContentSize().width/2,bgSp:getContentSize().height/2))
                    finishedSp:setTag(1055) -- 防止重复
                    bgSp:addChild(finishedSp,1)
                end

                -- 取消选择
                local function cancelSelectFunc(targetTag)
                    -- 装备精灵恢复透明度
                    local bgSp = tolua.cast(cell:getChildByTag(targetTag),"CCSprite")
                    bgSp:setOpacity(255)
                    local iconSp = tolua.cast(bgSp:getChildByTag(10901),"CCSprite")
                    iconSp:setOpacity(255)
                    -- 移除打勾
                    local finishedSp =tolua.cast(bgSp:getChildByTag(1055),"CCSprite")
                    finishedSp:removeFromParentAndCleanup(true)
                    finishedSp = nil
                end

                -- 判断是否已经加入
                for k,v in pairs(self.selectedEquipList) do
                    if v==tag then
                        -- 已经选中，则取消选择
                        table.remove(self.selectedEquipList,k)
                        cancelSelectFunc(v)
                        do return end
                    end
                end
                -- 如果没满，则顺序加入
                if SizeOfTable(self.selectedEquipList)<(6-superEquipVoApi:getSelectNum(self.equipColor)) then
                    -- 先存储tag，因为tag唯一，最后转换成id
                    table.insert(self.selectedEquipList,tag)
                    selectFunc(tag)
                else
                    -- 满了之后，需要移除第一个
                    local firstTag = self.selectedEquipList[1]
                    table.remove(self.selectedEquipList,1)
                    cancelSelectFunc(firstTag)
                    -- 添加新的
                    table.insert(self.selectedEquipList,tag)
                    selectFunc(tag)
                end
                
            end

            if self.equipList~=nil then
                local equipCfg
                for k,v in pairs(self.equipList) do
                    local equipNum = v.num>6 and 6 or v.num
                    for num=1,equipNum do
                        equipCfg = superEquipVoApi:getEquipCfgById(v.id)
                        local sprite = superEquipVoApi:getEquipIcon(v.id,touch,nil,nil,equipCfg.qiangdu)
                        sprite:setAnchorPoint(ccp(0.5,0.5))
                        -- 每个k最多有6个一样的，所以*10，间隔开
                        sprite:setTag(k*10+num)
                        sprite:setIsSallow(false)
                        sprite:setTouchPriority((-(self.mylayerNum-1)*20-3))
                        local wid = sprite:getContentSize().width*0.85       
                        sprite:setPosition(38+wid/2+wid*numX+15*numX,self.cellHeight-100-20-numY*230)
                        sprite:setScale(0.85)
                        cell:addChild(sprite,2)
                        numX=numX+1
                        if numX>2 then
                            numX=0
                            numY=numY+1
                        end
                    end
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
    end
end

function selectEquipDialog:initEquipSkillCell()
    local posY = self.bgLayer:getContentSize().height-65-self.tvHeight-G_getLS(20,10)
    if self.tipLb then
        posY = self.tipLb:getPositionY() - self.tipLb:getContentSize().height-G_getLS(20,10)
    end
    if self.doType==3 and redEquipVoApi:techTreeOpen()==true then

        local skillBg = LuaCCScale9Sprite:createWithSpriteFrameName("troops_bkg2.png",CCRect(15, 10, 2, 2),function()end)
        skillBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30, 180))
        skillBg:setAnchorPoint(ccp(0.5,1))
        skillBg:setPosition(self.bgLayer:getContentSize().width/2, posY-20)
        self.bgLayer:addChild(skillBg,1)
        posY = skillBg:getPositionY()-skillBg:getContentSize().height

        local bgWidth = skillBg:getContentSize().width
        local bgHeight = skillBg:getContentSize().height

        local skillTitleBg=CCSprite:createWithSpriteFrameName("troops_titleBkg.png")
        skillTitleBg:setAnchorPoint(ccp(0.5,1))
        skillTitleBg:setPosition(bgWidth/2,bgHeight)
        skillBg:addChild(skillTitleBg,1)

        local skillTitlelb = GetTTFLabelWrap(getlocal("skill_select"),G_getLS(20,18),CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        skillTitlelb:setAnchorPoint(ccp(0.5,1))
        skillTitlelb:setPosition(ccp(skillTitleBg:getContentSize().width/2, skillTitleBg:getContentSize().height))
        skillTitleBg:addChild(skillTitlelb)
        
        local skillTb = redEquipVoApi:getEquipSkillFoyBattle()
        local skillNum = SizeOfTable(skillTb)
        if skillNum<=0 then
            local noSkillLb = GetTTFLabelWrap(getlocal("seTechTree_skillNo"),G_t4,CCSizeMake(bgWidth-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            noSkillLb:setAnchorPoint(ccp(0.5,0.5))
            noSkillLb:setPosition(ccp(skillBg:getContentSize().width/2, skillBg:getContentSize().height/2))
            skillBg:addChild(noSkillLb)
            do return posY end
        end
        local posXTb = G_getIconSequencePosx(2,bgWidth/5,bgWidth/2,skillNum)
        local posY1 = bgHeight/2-15
        self.selectSkillId = nil
        local selectSp = CCSprite:createWithSpriteFrameName("equipTree_skillSelect.png")
        selectSp:setAnchorPoint(ccp(0.5,0.5))
        selectSp:setPosition(posXTb[1],posY1)
        selectSp:setVisible(false)
        skillBg:addChild(selectSp,2)

        local function clickHandler(param1,param2,tag)
            PlayEffect(audioCfg.mouseClick)
            local skillId = math.floor(tag/100)
            tag = tag%100
            local classId = math.floor(tag/10)
            local num = tag%10
            local function showSkillDesc()
                local td=smallDialog:new()
                local tabStr = {" ",redEquipVoApi:getTreeSkillDesc(classId,skillId)," ",redEquipVoApi:getTreeSkillName(classId,skillId)," "}
                local tabColor = {G_ColorWhite,G_ColorWhite,G_ColorWhite,G_subTitleColor,G_ColorWhite}
                local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.mylayerNum+1,tabStr,G_t5,tabColor)
                sceneGame:addChild(dialog,self.mylayerNum+1)
            end
            if self.selectSkillId~=redEquipVoApi:getSkillStr(classId,skillId) then
                if redEquipVoApi:checkSkillCanBattle(classId,skillId,self.bType)==true then
                    self.selectSkillId = redEquipVoApi:getSkillStr(classId,skillId)
                    selectSp:setPositionX(posXTb[num])
                    selectSp:setVisible(true)
                end
            else
                selectSp:setVisible(false)
                self.selectSkillId = nil
            end
            showSkillDesc()
        end
        local num = 1
        for classId,skillId in pairs(skillTb) do

            local cfg = redEquipVoApi:getTreeSkillCfg(classId,skillId)
            local bgPic = "equipTree_skillBg1.png"
            local iconPic = cfg.icon
            local iconScale = 0.6

            local skillIconBgSp = LuaCCSprite:createWithSpriteFrameName(bgPic,clickHandler)
            skillIconBgSp:setAnchorPoint(ccp(0.5,0.5))
            skillIconBgSp:setPosition(posXTb[num],posY1)
            skillIconBgSp:setTag(skillId*100+classId*10+num)
            skillIconBgSp:setTouchPriority(-(self.mylayerNum-1)*20-6)
            skillBg:addChild(skillIconBgSp,1)

            local skillIconSp = CCSprite:createWithSpriteFrameName(iconPic)
            skillIconSp:setAnchorPoint(ccp(0.5,0.5))
            skillIconSp:setPosition(getCenterPoint(skillIconBgSp))
            skillIconSp:setScale(iconScale)
            skillIconBgSp:addChild(skillIconSp,1)

            -- 已被占用
            if redEquipVoApi:checkSkillCanBattle(classId,skillId,self.bType)==false then
                skillIconBgSp:setColor(G_ColorBlack)
                skillIconSp:setColor(G_ColorBlack)

                local occupylb = GetTTFLabelWrap(getlocal("superEquip_battle"),G_getLS(20,18),CCSizeMake(skillIconBgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                occupylb:setAnchorPoint(ccp(0.5,0.5))
                occupylb:setPosition(getCenterPoint(skillIconBgSp))
                skillIconBgSp:addChild(occupylb,2)
            end

            -- local skillNamelb = GetTTFLabelWrap(redEquipVoApi:getTreeSkillName(classId,skillId),G_getLS(20,18),CCSizeMake(bgWidth/skillNum,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            -- skillNamelb:setAnchorPoint(ccp(0.5,1))
            -- skillNamelb:setPosition(skillIconBgSp:getPositionX(),skillIconBgSp:getPositionY()-skillIconBgSp:getContentSize().height/2-10)
            -- skillBg:addChild(skillNamelb)

            num = num + 1
        end
    end
    return posY
end

function selectEquipDialog:close()
    self.doType = nil
    self.selectedEquip = nil
    if self.tv then
        self.tv:removeFromParentAndCleanup(true)
        self.tv = nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    if self.dialogLayer then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
end



