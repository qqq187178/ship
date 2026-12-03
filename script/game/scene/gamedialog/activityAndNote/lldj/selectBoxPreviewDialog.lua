--[[
	选择主题界面中宝箱的弹窗
]]

selectBoxPreviewDialog=newSmallDialog:new(data)

function selectBoxPreviewDialog:new(data)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.data=data

    self.dialogHeight=500
    local listSize = SizeOfTable((data.rewardlist2 or {}))
    local iconSize = 80   
    if listSize>4 then
        self.dialogHeight = 420 + math.floor(listSize/4)*(iconSize + 20)
    end 
    return nc
end

function selectBoxPreviewDialog:initContent()
    self.bgSize = CCSizeMake(self.dialogWidth, self.dialogHeight)
    
    local data=self.data
    local iconSize = 80   
    
    local posY = self.bgSize.height - 50
    --提示
    local titleStr = data.desStr1 or ""
 	G_addLb(self.bgLayer, ccp(self.bgSize.width * 0.5, posY ),titleStr, G_getLS(25, 21),
            {anchorCcp = ccp(0.5, 1)})

 	--奖励
 	local rewardList = data.rewardlist1 or {}
    local listSize = SizeOfTable(rewardList)
    local iconPosX= {}
    	iconPosX[1] = {self.bgSize.width/2}
    	iconPosX[2] = {self.bgSize.width/2-60,self.bgSize.width/2+60}
    	iconPosX[3] = {self.bgSize.width/2-150,self.bgSize.width/2,self.bgSize.width/2+150}
    	iconPosX[4] = {self.bgSize.width/2-210,self.bgSize.width/2 - 70, self.bgSize.width/2 + 70,self.bgSize.width/2+210}

    if listSize>4 then
        listSize=4
    end
    local _xIndex=1
    local posMap = iconPosX[listSize]
    posY = posY - 90
    for k,v in pairs(rewardList) do
    	local pos = ccp(posMap[_xIndex],posY)
        

        G_addItem(self.bgLayer, self.layerNum, pos, iconSize, v, {anchorCcp=ccp(0.5,0.5),isShowNum=true,touchNum=4})


        _xIndex=_xIndex+1
        if k%3==0 then
            _xIndex=1
            posY=posY-iconSize-20
        end
    end

    posY = posY - 80
    --一根线
    -- G_addScale9Sp(self.bgLayer,ccp(self.bgSize.width * 0.5, posY ), "new_cutline.png", CCRect(27, 3, 1, 1),CCSizeMake(self.bgSize.width - 80,6),{anchorCcp=ccp(0.5,0.5)})

    posY = posY - 30
    --提示
    local titleStr = data.desStr2 or ""
 	G_addLb(self.bgLayer, ccp(self.bgSize.width * 0.5, posY ),titleStr, G_getLS(25, 21),
            {anchorCcp = ccp(0.5, 1)})

 	posY = posY - 90
 	--奖励
 	local rewardList = data.rewardlist2 or {}
    local iconSize = 80
    local listSize = SizeOfTable(rewardList)
    if listSize>4 then
        listSize=4
    end
    local _xIndex=1
    local posMap = iconPosX[listSize]
    for k,v in pairs(rewardList) do
    	local pos = ccp(posMap[_xIndex],posY)

        G_addItem(self.bgLayer, self.layerNum, pos, iconSize, v, {anchorCcp=ccp(0.5,0.5),isShowNum=false,touchNum=4})

        _xIndex=_xIndex+1
        if k% 4 ==0 then
            _xIndex=1
            posY=posY-iconSize-20
        end
    end

end

return selectBoxPreviewDialog