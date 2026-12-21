interface ServiceProps{
    name: string
    price: number
}


function types({name, price}: ServiceProps) {
  return (
    <div>

      <h1>{name}</h1>
      <h2>{price}</h2>

    </div>
  )
}

export default types
