-- 金色传说 奖励选择的小弹板
acJscs2SelectSD = smallDialog:new()
function acJscs2SelectSD:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 590
    nc.thisH = 850

    return nc
end

function acJscs2SelectSD:init(layerNum, parent, callBack,paramA,paramB)
    
    self.layerNum = layerNum
    self.parent = parent
    self.callBack = callBack
    self.paramA = paramA
    self.paramB = paramB
    self.selectPic = {}
    self.selectPic2 = {}

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local titleStr=getlocal("ac_jscs2_lb7")
    local titleLb = GetTTFLabel(titleStr, 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("ac_common_close.png", "ac_common_close_down.png", "ac_common_close_down.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.thisW - 3, self.thisH+2)


    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:addChild(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

function acJscs2SelectSD:initTableView()
    local vo=acJscs2VoApi:getAcVo()
    self.p1num = vo.jscs2_p1

    local task2TotalNum = vo.acCfg.baseMaxValue
    for k, v in pairs(vo.acCfg.choiceList[1]) do
        if v.index == self.paramA then
            task2TotalNum = task2TotalNum + v.addValue
        end
    end
    for k, v in pairs(vo.acCfg.choiceList[2]) do
        if v.index == self.paramB then
            task2TotalNum = task2TotalNum + v.addValue
        end
    end

    --desc 两个副标题
    G_addLb(self.bgLayer,ccp(self.thisW/2, self.thisH-50),getlocal("ac_jscs2_lb8"),G_getLS(20,16), {fColor=G_attributeColor, anchorCcp=ccp(0.5,1)})
    G_addSp(self.bgLayer, ccp(self.thisW/2, self.thisH-75), "ac_jscs2_select_titelbkg.png", {anchorCcp = ccp(0.5, 1)})
    G_addLb(self.bgLayer,ccp(self.thisW/2, self.thisH-80),getlocal("ac_jscs2_lb9"),G_getLS(20,16), {fColor=G_attributeColor, anchorCcp=ccp(0.5,1)})
    G_addSp(self.bgLayer, ccp(self.thisW/2, self.thisH/2+40), "ac_jscs2_select_titelbkg.png", {anchorCcp = ccp(0.5, 1)})
    G_addLb(self.bgLayer,ccp(self.thisW/2, self.thisH/2+35),getlocal("ac_jscs2_lb10"),G_getLS(20,16), {fColor=G_attributeColor, anchorCcp=ccp(0.5,1)})

    --选择界面bkg
    local select1Bkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jscs2_select_bkg.png",CCRect(30, 30, 10, 10),function()end)
    select1Bkg:setContentSize(CCSizeMake(self.thisW-10,270))
    select1Bkg:setAnchorPoint(ccp(0,1))
    select1Bkg:setPosition(5,self.thisH-75-37)
    self.bgLayer:addChild(select1Bkg)

    local select2Bkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jscs2_select_bkg.png",CCRect(30, 30, 10, 10),function()end)
    select2Bkg:setContentSize(CCSizeMake(self.thisW-10,315))
    select2Bkg:setAnchorPoint(ccp(0,1))
    select2Bkg:setPosition(5,self.thisH/2+3)
    self.bgLayer:addChild(select2Bkg)

    local select3Bkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jscs2_select_bkg.png",CCRect(30, 30, 10, 10),function()end)
    select3Bkg:setContentSize(CCSizeMake(self.thisW-10,20))
    select3Bkg:setAnchorPoint(ccp(0,0))
    select3Bkg:setPosition(5,5)
    select3Bkg:setOpacity(0)
    self.bgLayer:addChild(select3Bkg)

    --选择号位 vo.acCfg.choiceList[1] 实现图标超出范围时自动换行，固定居中
    local itemW = 100
    local itemSpace = 20
    local nodeW = 0
    local nodeH = 1
    for k, v in pairs(vo.acCfg.choiceList[1]) do
        if v.value~=0 then
            if v.value~=7 then
                nodeW = nodeW + 1
            else
                nodeW = nodeW + 2
            end
        end
    end
    for k, v in pairs(vo.acCfg.choiceList[1]) do
        if v.value==7 then
            if #vo.acCfg.choiceList[1] == 5 then
                nodeW = 3
                nodeH = 2
            end
        end
    end
    if nodeW > 4 then
        nodeW = 4
        nodeH = 2
    end

    local itemNode = CCNode:create()
    itemNode:setContentSize(CCSizeMake(itemSpace * (nodeW - 1) + itemW * (nodeW),(itemW + 35) * (nodeH - 1) + itemW))
    itemNode:setAnchorPoint(ccp(0.5,0.5))
    itemNode:setPosition(self.thisW/2 + 60,G_getH(select1Bkg)/2+20)--150
    select1Bkg:addChild(itemNode,1)

    local function btn1Handler(tag)
        local vo=acJscs2VoApi:getAcVo()
        self.p1num = vo.jscs2_p1
        self.paramA = tag - 200
        self:refreshSelectPic1(tag - 200)
        task2TotalNum = vo.acCfg.baseMaxValue
        for k, v in pairs(vo.acCfg.choiceList[1]) do
            if v.index == self.paramA then
                task2TotalNum = task2TotalNum + v.addValue
            end
        end
        for k, v in pairs(vo.acCfg.choiceList[2]) do
            if v.index == self.paramB then
                task2TotalNum = task2TotalNum + v.addValue
            end
        end
        self.lb:setString(getlocal("ac_redbagback_lb3",{self.p1num,task2TotalNum}))
        self.getBtn:setEnabled(true)
        if self.p1num < task2TotalNum then
            self.getBtn:setEnabled(false)
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jscs2 then
                acJscs2VoApi:updateData(sData.data.jscs2) 
            end
        end
        socketHelper:jscs2_set(self.paramA,self.paramB,realSwitchSubTab)
    end
    local curY = 0
    local curX = 0
    if nodeH == 2 then
        curY = 135
    end
    for k, v in pairs(vo.acCfg.choiceList[1]) do
        if v.value ~= 0 then
            if v.value~=7 then
                if curX + 100 <= (itemSpace * (nodeW - 1) + itemW * (nodeW)) then
                    G_addBtn(itemNode, self.layerNum, ccp(curX, curY),nil, "aum_posBg1.png", "aum_posBg1.png" ,btn1Handler, {anchorCcp=ccp(0,0), touchNum=5,tag = 200 + v.index, scale = 9/12}) --背景框
                    G_addSp(itemNode, ccp(curX, curY + 10), "acJscs2_icon_p1.png", {scale=0.5, anchorCcp=ccp(0,1)}) --兑换用物品的图标
                    G_addLb(itemNode, ccp(curX + 45, curY-5), "+" .. v.addValue, G_getLS(16,15) ,{anchorCcp=ccp(0,1)}) --兑换用物品的图标
                    self.selectPic[v.index] = LuaCCScale9Sprite:createWithSpriteFrameName("jscs2_inherit_select2.png",CCRect(25, 25, 1, 1),function()end) -- 选中的框
                    self.selectPic[v.index]:setContentSize(CCSizeMake(100,100))
                    self.selectPic[v.index]:setAnchorPoint(ccp(0,0))
                    self.selectPic[v.index]:setVisible(false)
                    self.selectPic[v.index]:setPosition(curX-5, curY-5)
                    itemNode:addChild(self.selectPic[v.index],5)
                    G_addSp(itemNode, ccp(curX+45, curY+45), "aum_posIcon_"..v.value..".png", {scale = 5/6, anchorCcp=ccp(0.5,0.5)})--套装部位图标
                else
                    curX = 0
                    curY = 0
                    G_addBtn(itemNode, self.layerNum, ccp(curX, curY),nil, "aum_posBg1.png", "aum_posBg1.png" ,btn1Handler, {anchorCcp=ccp(0,0), touchNum=5,tag = 200 + v.index, scale = 9/12}) 
                    G_addSp(itemNode, ccp(curX, curY + 10), "acJscs2_icon_p1.png", {scale=0.5, anchorCcp=ccp(0,1)}) --兑换用物品的图标
                    G_addLb(itemNode, ccp(curX + 45, curY-5), "+" .. v.addValue, G_getLS(16,15) ,{anchorCcp=ccp(0,1)}) --兑换用物品的图标
                    self.selectPic[v.index] = LuaCCScale9Sprite:createWithSpriteFrameName("jscs2_inherit_select2.png",CCRect(25, 25, 1, 1),function()end) -- 选中的框
                    self.selectPic[v.index]:setContentSize(CCSizeMake(100,100))
                    self.selectPic[v.index]:setAnchorPoint(ccp(0,0))
                    self.selectPic[v.index]:setVisible(false)
                    self.selectPic[v.index]:setPosition(curX-5, curY-5)
                    itemNode:addChild(self.selectPic[v.index],5)
                    G_addSp(itemNode, ccp(curX+45, curY+45), "aum_posIcon_"..v.value..".png", {scale = 5/6, anchorCcp=ccp(0.5,0.5)})--套装部位图标
                end
                curX = curX + 110
            else
                if curX + 186 <= (itemSpace * (nodeW - 1) + itemW * (nodeW)) then
                    G_addBtn(itemNode, self.layerNum, ccp(curX, curY),nil, "aum_posBg2.png", "aum_posBg2.png" ,btn1Handler, {anchorCcp=ccp(0,0), touchNum=5,tag = 200 + v.index,scale = 9/10}) 
                    G_addSp(itemNode, ccp(curX, curY + 10), "acJscs2_icon_p1.png", {scale=0.5, anchorCcp=ccp(0,1)}) --兑换用物品的图标
                    G_addLb(itemNode, ccp(curX + 45, curY-5), "+" .. v.addValue, G_getLS(16,15) ,{anchorCcp=ccp(0,1)}) --兑换用物品的图标
                    self.selectPic[v.index] = LuaCCScale9Sprite:createWithSpriteFrameName("jscs2_inherit_select2.png",CCRect(25, 25, 1, 1),function()end) -- 选中的框
                    self.selectPic[v.index]:setContentSize(CCSizeMake(177.4,100))
                    self.selectPic[v.index]:setAnchorPoint(ccp(0,0))
                    self.selectPic[v.index]:setVisible(false)
                    self.selectPic[v.index]:setPosition(curX-5, curY-5)
                    itemNode:addChild(self.selectPic[v.index],5)
                    G_addSp(itemNode, ccp(curX+83.7, curY+45), "aum_posIcon_"..v.value..".png", {scale = 6/6, anchorCcp=ccp(0.5,0.5)})--套装部位图标
                else
                    curX = 0
                    curY = 0
                    G_addBtn(itemNode, self.layerNum, ccp(curX, curY),nil, "aum_posBg2.png", "aum_posBg2.png" ,btn1Handler, {anchorCcp=ccp(0,0), touchNum=5,tag = 200 + v.index,scale = 9/10}) 
                    G_addSp(itemNode, ccp(curX, curY + 10), "acJscs2_icon_p1.png", {scale=0.5, anchorCcp=ccp(0,1)}) --兑换用物品的图标
                    G_addLb(itemNode, ccp(curX + 45, curY-5), "+" .. v.addValue, G_getLS(16,15) ,{anchorCcp=ccp(0,1)}) --兑换用物品的图标
                    self.selectPic[v.index] = LuaCCScale9Sprite:createWithSpriteFrameName("jscs2_inherit_select2.png",CCRect(25, 25, 1, 1),function()end) -- 选中的框
                    self.selectPic[v.index]:setContentSize(CCSizeMake(177.4,100))
                    self.selectPic[v.index]:setAnchorPoint(ccp(0,0))
                    self.selectPic[v.index]:setVisible(false)
                    self.selectPic[v.index]:setPosition(curX-5, curY-5)
                    itemNode:addChild(self.selectPic[v.index],5)
                    G_addSp(itemNode, ccp(curX+83.7, curY+45), "aum_posIcon_"..v.value..".png", {scale = 6/6, anchorCcp=ccp(0.5,0.5)})--套装部位图标
                end
                curX = curX + 196
            end
        end
    end

    G_addBtn(select1Bkg, self.layerNum, ccp(30, G_getH(select1Bkg)/2+15),nil, "aum_posBg1.png", "aum_posBg1.png" ,btn1Handler, {anchorCcp=ccp(0,0.5), touchNum=5,tag = 201, scale = 9/12}) 
    self.selectPic[1] = LuaCCScale9Sprite:createWithSpriteFrameName("jscs2_inherit_select2.png",CCRect(25, 25, 1, 1),function()end) -- 选中的框
    self.selectPic[1]:setContentSize(CCSizeMake(100,100))
    self.selectPic[1]:setAnchorPoint(ccp(0,0.5))
    self.selectPic[1]:setVisible(false)
    self.selectPic[1]:setPosition(25, G_getH(select1Bkg)/2+15)
    select1Bkg:addChild(self.selectPic[1],5)
    G_addSp(select1Bkg, ccp(75, G_getH(select1Bkg)/2+15), "ac_jscs2_select_Q.png", {scale = 6/6, anchorCcp=ccp(0.5,0.5)})
    G_addLb(select1Bkg, ccp(30, G_getH(select1Bkg)/2-30), getlocal("ac_jscs2_lb13"), G_getLS(20,15) ,{anchorCcp=ccp(0,1)}) --兑换用物品的图标

    self:refreshSelectPic1(self.paramA)

    --选择套装
    local itemW2 = 100
    local itemSpace2 = 20
    local nodeW2 = 0
    local nodeH2 = 1
    for k, v in pairs(vo.acCfg.choiceList[2]) do
        if v.value~=0 then
            nodeW2 = nodeW2 + 1
        end
    end
    if nodeW2 > 4 then
        nodeW2 = 4
        nodeH2 = 2
    end

    local itemNode2 = CCNode:create()
    itemNode2:setContentSize(CCSizeMake(itemSpace2 * (nodeW2 - 1) + itemW2 * (nodeW2),(itemW2 + 35) * (nodeH2 - 1) + itemW2))
    itemNode2:setAnchorPoint(ccp(0.5,0.5))
    itemNode2:setPosition(self.thisW/2 + 60,G_getH(select2Bkg)/2+20)--150
    select2Bkg:addChild(itemNode2,1)

    local function btn2Handler(tag)
        local vo=acJscs2VoApi:getAcVo()
        self.p1num = vo.jscs2_p1
        self.paramB = tag - 300
        self:refreshSelectPic2(tag - 300)
        task2TotalNum = vo.acCfg.baseMaxValue
        for k, v in pairs(vo.acCfg.choiceList[1]) do
            if v.index == self.paramA then
                task2TotalNum = task2TotalNum + v.addValue
            end
        end
        for k, v in pairs(vo.acCfg.choiceList[2]) do
            if v.index == self.paramB then
                task2TotalNum = task2TotalNum + v.addValue
            end
        end
        self.lb:setString(getlocal("ac_redbagback_lb3",{self.p1num,task2TotalNum}))
        self.getBtn:setEnabled(true)
        if self.p1num < task2TotalNum then
            self.getBtn:setEnabled(false)
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jscs2 then
                acJscs2VoApi:updateData(sData.data.jscs2) 
            end
        end
        socketHelper:jscs2_set(self.paramA,self.paramB,realSwitchSubTab)
    end
    local curY2 = 0
    local curX2 = 0
    if nodeH2 == 2 then
        curY2 = 135
    end
    for k, v in pairs(vo.acCfg.choiceList[2]) do
        if v.value ~= 0 then
            if curX2 + 100 <= (itemSpace2 * (nodeW2 - 1) + itemW2 * (nodeW2)) then
                G_addBtn(itemNode2, self.layerNum, ccp(curX2, curY2),nil, "ac_jscs2_select_itembkg.png", "ac_jscs2_select_itembkg.png" ,btn2Handler, {anchorCcp=ccp(0,0), touchNum=5,tag = 300 + v.index,scale = 9/10}) --背景框
                G_addSp(itemNode2, ccp(curX2, curY2 + 15), "acJscs2_icon_p1.png", {scale=0.5, anchorCcp=ccp(0,1)}) --兑换用物品的图标
                G_addLb(itemNode2, ccp(curX2 + 45, curY2), "+" .. v.addValue, G_getLS(16,15) ,{anchorCcp=ccp(0,1)}) --兑换用物品的图标                    
                self.selectPic2[v.index] = G_addSp(itemNode2, ccp(curX2+41.4, curY2+47.25), "bg_selected_jscs2.png", {scale=0.9, anchorCcp=ccp(0.5,0.5)}) -- 选中的框
                self.selectPic2[v.index]:setVisible(false)
                G_addSp(itemNode2, ccp(curX2+45, curY2+45), "aum_suitIcon_"..v.value..".png", {scale = 6/6, anchorCcp=ccp(0.5,0.5)})--套装部位图标
            else
                curX2 = 0
                curY2 = 0
                G_addBtn(itemNode2, self.layerNum, ccp(curX2, curY2),nil, "ac_jscs2_select_itembkg.png", "ac_jscs2_select_itembkg.png" ,btn2Handler, {anchorCcp=ccp(0,0), touchNum=5,tag = 300 + v.index,scale = 9/10}) --背景框
                G_addSp(itemNode2, ccp(curX2, curY2 + 15), "acJscs2_icon_p1.png", {scale=0.5, anchorCcp=ccp(0,1)}) --兑换用物品的图标
                G_addLb(itemNode2, ccp(curX2 + 45, curY2), "+" .. v.addValue, G_getLS(16,15) ,{anchorCcp=ccp(0,1)}) --兑换用物品的图标                    
                self.selectPic2[v.index] = G_addSp(itemNode2, ccp(curX2+41.4, curY2+47.25), "bg_selected_jscs2.png", {scale=0.9, anchorCcp=ccp(0.5,0.5)}) -- 选中的框
                self.selectPic2[v.index]:setVisible(false)
                G_addSp(itemNode2, ccp(curX2+45, curY2+45), "aum_suitIcon_"..v.value..".png", {scale = 6/6, anchorCcp=ccp(0.5,0.5)})--套装部位图标
            end
            curX2 = curX2 + 110
        end
    end

    G_addBtn(select2Bkg, self.layerNum, ccp(30, G_getH(select2Bkg)/2+15),nil, "ac_jscs2_select_itembkg.png", "ac_jscs2_select_itembkg.png" ,btn2Handler, {anchorCcp=ccp(0,0.5), touchNum=5,tag = 301, scale = 9/10}) 
    self.selectPic2[1] = G_addSp(select2Bkg, ccp(70, G_getH(select2Bkg)/2+15), "bg_selected_jscs2.png", {scale=0.9, anchorCcp=ccp(0.5,0.5)}) -- 选中的框
    self.selectPic2[1]:setVisible(false)
    G_addSp(select2Bkg, ccp(70, G_getH(select2Bkg)/2+15), "ac_jscs2_select_YQ.png", {scale = 6/6, anchorCcp=ccp(0.5,0.5)})
    G_addLb(select2Bkg, ccp(30, G_getH(select2Bkg)/2-30), getlocal("ac_jscs2_lb13"), G_getLS(20,15) ,{anchorCcp=ccp(0,1)}) --兑换用物品的图标


    self:refreshSelectPic2(self.paramB)

    --消耗 两个按钮
    local function getReward()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jscs2 then
                acJscs2VoApi:updateData(sData.data.jscs2) 
                local rewardData = sData.data.jscs2.reward.aum
                self.callBack(self.paramA,self.paramB,rewardData)
                self:close()
            end
        end
        socketHelper:jscs2_reward(realSwitchSubTab)
        G_dadian2("ac_jscs2_getUniform",1)
        
    end
    local btnable = true
    if self.p1num < task2TotalNum then
        btnable = false
    end
    local getBtn = G_addBtn(select3Bkg, self.layerNum, ccp(100, 5),getlocal("daily_scene_get"), "BtnRechargeSmall.png", "BtnRechargeSmall_Down.png" ,getReward, {scale=0.8,anchorCcp=ccp(0,0), touchNum=5,enabled=btnable}) 
    self.getBtn = getBtn
    --G_addSp(getBtn, ccp(-10, 100), "acJscs2_icon_p1.png", {scale=0.9, anchorCcp=ccp(0,0.5)})
    G_addItem(getBtn,self.layerNum+1,ccp(-10, 100),90,FormatItem(vo.acCfg.exchangeProp)[1],{anchorCcp=ccp(0,0.5)})
    self.lb = G_addLb(getBtn, ccp(80, 100),getlocal("ac_redbagback_lb3",{self.p1num,task2TotalNum}), G_getLS(22,16) ,{anchorCcp=ccp(0,0.5)})

    local function selectSure()
        self.callBack(self.paramA,self.paramB)
        self:close()
    end
    G_addBtn(select3Bkg, self.layerNum, ccp(self.thisW - 100, 5),getlocal("confirm"), "BtnOkSmall.png", "BtnOkSmall_Down.png" ,selectSure, {scale=0.8,anchorCcp=ccp(1,0), touchNum=5}) 

end

function acJscs2SelectSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end

function acJscs2SelectSD:refreshSelectPic1(paramA)
    for k, v in pairs(self.selectPic) do
        if k == paramA then
            v:setVisible(true)
        else
            v:setVisible(false)
        end
    end
end

function acJscs2SelectSD:refreshSelectPic2(paramB)
    for k, v in pairs(self.selectPic2) do
        if k == paramB then
            v:setVisible(true)
        else
            v:setVisible(false)
        end
    end
end