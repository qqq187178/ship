acGxzjBoxSDialog=newSmallDialog:new()

function acGxzjBoxSDialog:new(idx,state,callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.idx = idx
    nc.state = state
    nc.callBack = callBack

    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function acGxzjBoxSDialog:initContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    if tolua.cast(self.contentBg, "CCSprite") == nil then
        do return end
    end

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    G_addLb(self.contentBg, ccp(bgWidth/2,bgHeight-5), getlocal("activity_gxzj_boxlb"..self.state), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})

    local itemTb = FormatItem(acGxzjVoApi:getCfg().rewardList[self.idx].r,nil,true)
    self.itemNode = CCNode:create()
    self.contentBg:addChild(self.itemNode)
    local itemW = 100
    local itemSpace = 10
    local nodewidth = itemW*#itemTb + itemSpace*(#itemTb-1)
    local itemPosX = 0
    for k, v in pairs(itemTb) do
        G_addItem(self.itemNode, self.layerNum+1, ccp(itemPosX,0), itemW, v, {anchorCcp=ccp(0,0.5),isShowNum=true})
        itemPosX = itemPosX + itemW + itemSpace
    end
    self.itemNode:setPosition(ccp(bgWidth/2-nodewidth/2,bgHeight/2+20))

    local function close()
        self:close()
        if self.state == 2 and self.callBack then
            self.callBack()
        end
    end
    local btnStr = getlocal("confirm")
    local btnPic = "newUI_btn1.png"
    if self.state == 2 then
        btnStr = getlocal("daily_scene_get")
        btnPic = "newUI_btn2.png"
    end
    G_addBtn(self.contentBg, self.layerNum+1, ccp(bgWidth/2,10), btnStr, btnPic, btnPic, close, {anchorCcp=ccp(0.5,0)})
end
