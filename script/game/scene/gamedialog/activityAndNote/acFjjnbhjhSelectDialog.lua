acFjjnbhjhSelectDialog = {}

function acFjjnbhjhSelectDialog:new()
    local nc = {
        bgLayer = nil, --背景sprite
        dialogLayer, --对话框层
        closeBtn,
        tv,
        mylayerNum,
        bgSize,
        isTouch,
        isUseAmi,
        isMoved,
        keyTable,
        tankTable,
        slider,
        totalTroops,
        hei, -- 一共需要显示几行
        myCell,
        myTouchSp,
        selectedSp,
        topforbidSp, --顶端遮挡层
        bottomforbidSp, --底部遮挡层
        
        equipList, -- 当前品阶可以选择的所有装备 里面都是vo
        equipColor, -- 当前显示哪个品级的装备
        selectedEquipList, -- 已经选中的装备列表
        showEqList, --已经选择成功的装备列表
        
        selectMaxNum, --选择数量上限
        allTabs,
    }
    setmetatable(nc, self)
    self.__index = self
    return nc
end

-- color:品阶星级 1白色 2绿色 3蓝色 4紫色 5橙色
-- layerNum:层数
-- callBack:确定按钮回调
function acFjjnbhjhSelectDialog:showSelectEquipDialog(selectMaxNum, layerNum, callBack, showEqList)
    base:setWait()
    -- 回调方法
    self.selectCallBack = callBack
    -- 当前需要显示的品阶
    self.equipColor = 2
    self.selectedEquipList = {}
    --选择数量上限
    self.selectMaxNum = selectMaxNum
    self.showEqList = showEqList
    
    self.mylayerNum = layerNum
    local td = acFjjnbhjhSelectDialog:new()
    local dia = td:init(layerNum)
    sceneGame:addChild(dia, layerNum)
    base:cancleWait()
end

function acFjjnbhjhSelectDialog:initTabBtn(thisH)
    local function tabClick(idx)
        print(idx)
        for k, v in pairs(self.allTabs) do
            if v:getTag() == idx then
                v:setEnabled(false)
            else
                v:setEnabled(true)
            end
        end
        self.equipColor = idx
        self:refresh()
    end
    self.allTabs = {}
    local labTb = {"superEquip_tab_title_0", "superEquip_tab_title_2", "superEquip_tab_title_3", "superEquip_tab_title_4", "superEquip_tab_title_5"}
    local colorTb = {G_ColorWhite, G_ColorEquipGreen, G_ColorEquipBlue, G_ColorEquipPurple, G_ColorEquipOrange}
    for i = 2, 5 do
        local picName, picNameDown = G_getTabPicName(3)
        local tabBtn = CCMenuItemImage:create(picName, picNameDown, picNameDown)
        tabBtn:registerScriptTapHandler(tabClick)
        tabBtn:setAnchorPoint(ccp(0.5, 0.5))
        tabBtn:setTag(i)
        self.allTabs[i] = tabBtn
        -- tabBtn:setScaleX(0.8)
        local tabMenu = CCMenu:createWithItem(tabBtn)
        tabMenu:setTouchPriority(-(self.mylayerNum - 1) * 20 - 10)
        self.bgLayer:addChild(tabMenu, 5)
        
        local posY = thisH - 120
        if i == 2 then
            tabMenu:setPosition(ccp(80, posY))
            tabBtn:setEnabled(false)
        elseif i == 3 then
            tabMenu:setPosition(ccp(220, posY))
        elseif i == 4 then
            tabMenu:setPosition(ccp(360, posY))
        elseif i == 5 then
            tabMenu:setPosition(ccp(500, posY))
        end
        
        local lb = GetTTFLabel(getlocal(labTb[i]), 22)
        lb:setPosition(CCPointMake(tabBtn:getContentSize().width / 2, tabBtn:getContentSize().height / 2))
        tabBtn:addChild(lb, 1)
        -- lb:setScaleX(1.2)
        lb:setColor(colorTb[i])
        lb:setTag(31)
    end
end

function acFjjnbhjhSelectDialog:init(layerNum)
    self.dialogLayer = CCLayer:create()
    local tHeight = 900
    --背景
    local function touch()
    end
    
    local rect = CCRect(0, 0, 400, 350)
    local capInSet = CCRect(168, 86, 10, 10)
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("panelBg.png", capInSet, touch)
    self.bgLayer:setContentSize(CCSizeMake(600, tHeight));
    self.bgLayer:setTouchPriority((-(layerNum - 1) * 20 - 1))
    self.bgLayer:setIsSallow(true)
    self.bgLayer:setPosition(getCenterPoint(sceneGame))
    self.dialogLayer:addChild(self.bgLayer, 1)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelBg.png", capInSet, touch);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    local rect = G_VisibleSize
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg, 1);
    
    local titleSize = 36
    if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
        titleSize = 30
    end
    --title
    local titleLb = GetTTFLabel(getlocal("superEquip_select"), titleSize)
    titleLb:setAnchorPoint(ccp(0.5, 0.5));
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2 - 10, self.bgLayer:getContentSize().height - 38));
    self.bgLayer:addChild(titleLb, 2);
    
    self.noEqiupLb = GetTTFLabelWrap(getlocal("superEquip_no_equip_prompt"), 36, CCSize(self.bgLayer:getContentSize().width - 50, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    self.noEqiupLb:setAnchorPoint(ccp(0.5, 0.5))
    self.noEqiupLb:setColor(G_ColorGray)
    self.noEqiupLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height / 2 + 30))
    self.bgLayer:addChild(self.noEqiupLb, 2)
    
    --上面的取消按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png", "closeBtn_Down.png", "closeBtn_Down.png", close, nil, nil, nil);
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    closeBtnItem:setPosition(0, 0)
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 4)
    self.closeBtn:setPosition(ccp(self.bgLayer:getContentSize().width - closeBtnItem:getContentSize().width, self.bgLayer:getContentSize().height - closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)
    
    -- 选择完成
    local function selectFinishFunc()
        self:selectFinishHandler()
    end
    local okBtnItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", selectFinishFunc, nil, getlocal("confirm"), 25)
    okBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    okBtnItem:setPosition(self.bgLayer:getContentSize().width / 2, okBtnItem:getContentSize().height / 2 + 15)
    okBtn = CCMenu:createWithItem(okBtnItem)
    okBtn:setTouchPriority(-(layerNum - 1) * 20 - 4)
    okBtn:setPosition(ccp(0, 0))
    self.bgLayer:addChild(okBtn)
    
    --拥有坦克的 tableView
    self:initTableView()
    
    --以下代码处理上下遮挡层
    local function forbidClick()
        
    end
    local rect2 = CCRect(0, 0, 50, 50);
    local capInSet = CCRect(20, 20, 10, 10);
    self.topforbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", capInSet, forbidClick)
    self.topforbidSp:setTouchPriority(-(layerNum - 1) * 20 - 3)
    self.topforbidSp:setAnchorPoint(ccp(0, 1))
    self.bottomforbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", capInSet, forbidClick)
    self.bottomforbidSp:setTouchPriority(-(layerNum - 1) * 20 - 3)
    self.bottomforbidSp:setAnchorPoint(ccp(0, 0))
    local tvX, tvY = self.tv:getPosition()
    local topY = tvY + self.tv:getViewSize().height
    local topHeight = rect.height - topY
    self.topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth, 200))
    self.topforbidSp:setPosition(0, G_VisibleSizeHeight)
    self.dialogLayer:addChild(self.topforbidSp)
    self.bottomforbidSp:setContentSize(CCSize(G_VisibleSizeWidth, 120))
    self.bottomforbidSp:setPosition(0, 0)
    self.dialogLayer:addChild(self.bottomforbidSp)
    -- self:resetForbidLayer()
    self.topforbidSp:setVisible(false)
    self.bottomforbidSp:setVisible(false)
    --以上代码处理上下遮挡层
    
    self:initTabBtn(tHeight)
    self:refresh()
    return self.dialogLayer
end

function acFjjnbhjhSelectDialog:refresh()
    self.selectedEquipList = {}
    self.equipList = acFjjnbhjhVoApi:getFenJieList(self.equipColor)
    print_r(self.showEqList)
    for k, v in pairs(self.showEqList) do
        for k2, v2 in pairs(self.equipList) do
            if v == v2.sid then
                print(v, v2.sid)
                if v2.num > 1 then
                    v2.num = v2.num - 1
                else
                    table.remove(self.equipList, k2)
                end
                do break end
            end
        end
    end
    if SizeOfTable(self.equipList) <= 0 then
        self.noEqiupLb:setVisible(true)
    else
        self.noEqiupLb:setVisible(false)
    end
    -- local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    -- self.tv:recoverToRecordPoint(recordPoint)
end

--设置对话框里的tableView
function acFjjnbhjhSelectDialog:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgLayer:getContentSize().width, self.bgLayer:getContentSize().height - 320), nil)
    self.tv:setTableViewTouchPriority((-(self.mylayerNum - 1) * 20 - 3))
    self.tv:setPosition(ccp(0, 120))
    self.bgLayer:addChild(self.tv, 2)
    self.tv:setMaxDisToBottomOrTop(120)
    
    local rect = CCRect(0, 0, 50, 50);
    local capInSet = CCRect(20, 20, 10, 10);
    local function cellClick(hd, fn, idx)
    end
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", capInSet, cellClick)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width - 30, self.bgLayer:getContentSize().height - 300))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0, 0))
    backSprie:setPosition(ccp(15, 110))
    self.bgLayer:addChild(backSprie, 1)
end

-- 点击确定，完成选择装备
function acFjjnbhjhSelectDialog:selectFinishHandler()
    local id
    local idx
    local retTb = {}
    -- 遍历所有选中的装备tag
    for k, v in pairs(self.selectedEquipList) do
        idx = math.floor(v / 10) -- 在equipList中的key
        id = self.equipList[idx].sid -- 取出装备id
        table.insert(retTb, id)
    end
    if SizeOfTable(retTb) > 0 then
        self.selectCallBack(retTb)
    end
    self:close()
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function acFjjnbhjhSelectDialog:eventHandler(handler, fn, idx, cel)
    local hei = 0
    local cellHeight = self.bgLayer:getContentSize().height - 165 - 85
    if self.equipList ~= nil then
        local count = 0
        local equipNum = 0
        for k, v in pairs(self.equipList) do
            equipNum = v.num > self.selectMaxNum and self.selectMaxNum or v.num
            count = count + equipNum
            -- print(v.num, self.selectMaxNum, equipNum, count)
        end
        local countR = 0
        if count > self.selectMaxNum then
            countR = count - self.selectMaxNum
        end
        hei = math.ceil(countR / 3)
    end
    if fn == "numberOfCellsInTableView" then
        return 1
    elseif fn == "tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(600, hei * 230 + cellHeight)
        return tmpSize
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local numX = 0
        local numY = 0
        local function touch(tag)
            if self.tv:getIsScrolled() == true then
                do return end
            end
            PlayEffect(audioCfg.mouseClick)
            
            -- 选择装备
            local function selectFunc(targetTag)
                -- 装备精灵变化透明度
                local bgSp = tolua.cast(cell:getChildByTag(targetTag), "CCSprite")
                bgSp:setOpacity(130)
                local iconSp = tolua.cast(bgSp:getChildByTag(10901), "CCSprite")
                iconSp:setOpacity(130)
                -- 打勾
                local finishedSp = CCSprite:createWithSpriteFrameName("superEquip_advance_check.png")
                finishedSp:setPosition(ccp(bgSp:getContentSize().width / 2, bgSp:getContentSize().height / 2))
                finishedSp:setTag(1055) -- 防止重复
                bgSp:addChild(finishedSp, 1)
            end
            
            -- 取消选择
            local function cancelSelectFunc(targetTag)
                -- 装备精灵恢复透明度
                local bgSp = tolua.cast(cell:getChildByTag(targetTag), "CCSprite")
                bgSp:setOpacity(255)
                local iconSp = tolua.cast(bgSp:getChildByTag(10901), "CCSprite")
                iconSp:setOpacity(255)
                -- 移除打勾
                local finishedSp = tolua.cast(bgSp:getChildByTag(1055), "CCSprite")
                finishedSp:removeFromParentAndCleanup(true)
                finishedSp = nil
            end
            
            -- 判断是否已经加入
            for k, v in pairs(self.selectedEquipList) do
                if v == tag then
                    -- 已经选中，则取消选择
                    table.remove(self.selectedEquipList, k)
                    cancelSelectFunc(v)
                    do return end
                end
            end
            -- 如果没满，则顺序加入
            if SizeOfTable(self.selectedEquipList) < (self.selectMaxNum - planeVoApi:getSelectNum(self.equipColor)) then
                -- 先存储tag，因为tag唯一，最后转换成id
                table.insert(self.selectedEquipList, tag)
                selectFunc(tag)
            else
                -- 满了之后，需要移除第一个
                local firstTag = self.selectedEquipList[1]
                table.remove(self.selectedEquipList, 1)
                cancelSelectFunc(firstTag)
                -- 添加新的
                table.insert(self.selectedEquipList, tag)
                selectFunc(tag)
            end
            
        end
        
        if self.equipList ~= nil then
            local equipCfg
            G_dayin(self.equipList)
            for k, v in pairs(self.equipList) do
                local equipNum = v.num > self.selectMaxNum and self.selectMaxNum or v.num
                print("equipNum", equipNum, "v.num", v.num, "self.selectMaxNum", self.selectMaxNum)
                for num = 1, equipNum do
                    -- equipCfg = superEquipVoApi:getEquipCfgById(v.id)
                    local skillVo = self.equipList[k]
                    local sprite = planeVoApi:getSkillIcon(skillVo.sid, nil, touch, skillVo.num, 2)--superEquipVoApi:getEquipIcon(v.id, touch, nil, nil, equipCfg.qiangdu)
                    sprite:setAnchorPoint(ccp(0.5, 0.5))
                    -- 每个k最多有self.selectMaxNum个一样的，所以*10，间隔开
                    sprite:setTag(k * 10 + num)
                    sprite:setIsSallow(false)
                    sprite:setTouchPriority((-(self.mylayerNum - 1) * 20 - 2))
                    local wid = sprite:getContentSize().width * 1
                    sprite:setPosition(38 + wid / 2 + wid * numX + 15 * numX+40, hei * 230 + cellHeight - 100 - 20 - numY * 230)
                    sprite:setScale(1)
                    cell:addChild(sprite, 2)
                    numX = numX + 1
                    if numX > 2 then
                        numX = 0
                        numY = numY + 1
                    end
                end
            end
        end
        -- self.myCell = cell
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

--顶部和底部的遮挡层
function acFjjnbhjhSelectDialog:resetForbidLayer()
    local tvX, tvY = self.tv:getPosition()
    self.bottomforbidSp:setContentSize(CCSizeMake(640, tvY))
end

function acFjjnbhjhSelectDialog:close()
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
